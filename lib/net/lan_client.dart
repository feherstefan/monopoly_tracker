import 'dart:async';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../domain/commands/game_command.dart';
import '../domain/engine/rule_error.dart';
import '../domain/models/game_state.dart';
import '../domain/models/ledger_entry.dart';
import 'lan_host.dart' show CommandOutcome;
import 'protocol.dart';

typedef ChannelConnector = WebSocketChannel Function(Uri uri);

enum ClientLink { connecting, online, reconnecting, failed }

/// Why joining (or staying at) a table failed.
enum JoinError {
  /// Nothing answered at that address.
  unreachable,

  /// Something answered, but never said welcome.
  timeout,

  /// The room code didn't match.
  badRoom,

  /// The host runs an incompatible Carnet.
  protocol,

  /// The host removed this device.
  kicked,

  /// The host closed the table.
  hostClosed,
}

/// The joining side of protocol v1: connects, says hello, mirrors the
/// host's state, sends commands, and reconnects on its own after a drop.
class LanClient {
  LanClient({
    required this.uri,
    required this.room,
    required this.name,
    String? clientId,
    ChannelConnector? connector,
    this.pingEvery = const Duration(seconds: 4),
    this.deadAfter = const Duration(seconds: 12),
    this.answerTimeout = const Duration(seconds: 8),
    this.commandTimeout = const Duration(seconds: 10),
    this.maxBackoff = const Duration(seconds: 5),
  })  : clientId = clientId ?? _newClientId(),
        _connector = connector ?? WebSocketChannel.connect;

  final Uri uri;
  final String room;
  final String name;

  /// Stable for this join, so a reconnect resumes the same seat.
  final String clientId;
  final ChannelConnector _connector;
  final Duration pingEvery;
  final Duration deadAfter;
  final Duration answerTimeout;
  final Duration commandTimeout;
  final Duration maxBackoff;

  /// Called after any change to the fields below.
  void Function()? onChanged;

  ClientLink link = ClientLink.connecting;
  JoinError? error;
  String? seat;
  Set<String> taken = const {};
  GameState? state;
  bool hostCanUndo = false;
  List<LedgerEntry> struck = const [];

  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _sub;
  Timer? _heartbeat;
  DateTime _lastHeard = DateTime.now();
  bool _closed = false;
  int _nextId = 0;
  final Map<int, Completer<CommandOutcome>> _pending = {};
  Completer<bool>? _seatReply;

  static String _newClientId() {
    final r = Random.secure();
    return List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  void _changed() => onChanged?.call();

  /// Joins the table. Null once the host welcomed this device.
  Future<JoinError?> connect() async {
    link = ClientLink.connecting;
    _changed();
    final err = await _open();
    if (err != null) {
      _fail(err);
    }
    return err;
  }

  Future<JoinError?> _open() async {
    final WebSocketChannel ch;
    try {
      ch = _connector(uri);
      await ch.ready.timeout(answerTimeout);
    } catch (_) {
      return JoinError.unreachable;
    }
    if (_closed) {
      unawaited(ch.sink.close());
      return JoinError.hostClosed;
    }
    final welcome = Completer<JoinError?>();
    _channel = ch;
    _lastHeard = DateTime.now();
    _sub = ch.stream.listen(
      (frame) => _onFrame(ch, frame, welcome),
      onDone: () => _onDrop(ch, welcome),
      onError: (Object _) => _onDrop(ch, welcome),
      cancelOnError: true,
    );
    _write({
      't': Msg.hello,
      'proto': protocolVersion,
      'room': room,
      'clientId': clientId,
      'name': name,
      'seat': seat,
    });
    return welcome.future.timeout(answerTimeout, onTimeout: () {
      _dropChannel(ch);
      return JoinError.timeout;
    });
  }

  void _write(Map<String, Object?> m) {
    try {
      _channel?.sink.add(encodeMsg(m));
    } catch (_) {
      // Dropped mid-write; the stream's onDone handles it.
    }
  }

  void _onFrame(
      WebSocketChannel ch, Object? frame, Completer<JoinError?> welcome) {
    if (ch != _channel) return;
    _lastHeard = DateTime.now();
    final m = decodeMsg(frame);
    if (m == null) return;
    switch (m['t']) {
      case Msg.welcome:
        seat = m['seat'] as String?;
        taken = {...(m['taken'] as List? ?? const []).cast<String>()};
        link = ClientLink.online;
        error = null;
        _startHeartbeat();
        if (!welcome.isCompleted) welcome.complete(null);
        _changed();
      case Msg.reject:
        final reason =
            RejectReason.values.where((r) => r.name == m['reason']).firstOrNull;
        final err = switch (reason) {
          RejectReason.badRoom => JoinError.badRoom,
          RejectReason.kicked => JoinError.kicked,
          RejectReason.protocol || null => JoinError.protocol,
        };
        _dropChannel(ch);
        if (!welcome.isCompleted) {
          welcome.complete(err);
        } else {
          _fail(err);
        }
      case Msg.closed:
        _dropChannel(ch);
        if (!welcome.isCompleted) {
          welcome.complete(JoinError.hostClosed);
        } else {
          _fail(JoinError.hostClosed);
        }
      case Msg.state:
        try {
          state = GameState.fromJson(m['state'] as Map<String, dynamic>);
          hostCanUndo = m['canUndo'] == true;
          struck = [
            for (final e in m['struck'] as List? ?? const [])
              LedgerEntry.fromJson(e as Map<String, dynamic>)
          ];
          _changed();
        } catch (_) {
          // A state this build can't read: keep the last good one.
        }
      case Msg.roster:
        taken = {...(m['taken'] as List? ?? const []).cast<String>()};
        seat = m['you'] as String?;
        _changed();
      case Msg.seat:
        seat = m['playerId'] as String?;
        final reply = _seatReply;
        _seatReply = null;
        reply?.complete(m['ok'] == true);
        _changed();
      case Msg.result:
        final id = m['id'];
        final pending = id is int ? _pending.remove(id) : null;
        if (pending == null) return;
        final error =
            RuleError.values.where((r) => r.name == m['error']).firstOrNull;
        final fault =
            NetFault.values.where((f) => f.name == m['fault']).firstOrNull;
        pending.complete((
          error: error,
          fault: fault ??
              (m['error'] != null && error == null ? NetFault.failed : null),
        ));
      case Msg.pong:
        break;
    }
  }

  void _dropChannel(WebSocketChannel ch) {
    if (ch != _channel) return;
    _channel = null;
    _sub?.cancel();
    _sub = null;
    _heartbeat?.cancel();
    unawaited(ch.sink.close().catchError((Object _) {}));
    _failPending();
  }

  void _onDrop(WebSocketChannel ch, Completer<JoinError?> welcome) {
    if (ch != _channel) return;
    _dropChannel(ch);
    if (!welcome.isCompleted) {
      welcome.complete(JoinError.unreachable);
      return;
    }
    if (!_closed && link == ClientLink.online) unawaited(_reconnect());
  }

  void _failPending() {
    final pending = [..._pending.values];
    _pending.clear();
    for (final c in pending) {
      c.complete((error: null, fault: NetFault.offline));
    }
    final seatReply = _seatReply;
    _seatReply = null;
    seatReply?.complete(false);
  }

  void _fail(JoinError err) {
    error = err;
    link = ClientLink.failed;
    _heartbeat?.cancel();
    _changed();
  }

  static bool _fatal(JoinError e) =>
      e == JoinError.badRoom ||
      e == JoinError.protocol ||
      e == JoinError.kicked ||
      e == JoinError.hostClosed;

  Future<void> _reconnect() async {
    link = ClientLink.reconnecting;
    _changed();
    var delay = const Duration(milliseconds: 400);
    while (!_closed && link == ClientLink.reconnecting) {
      await Future<void>.delayed(delay);
      if (_closed || link != ClientLink.reconnecting) return;
      final err = await _open();
      if (err == null) return;
      if (_fatal(err)) {
        _fail(err);
        return;
      }
      final next = delay * 2;
      delay = next > maxBackoff ? maxBackoff : next;
    }
  }

  void _startHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat = Timer.periodic(pingEvery, (_) {
      final ch = _channel;
      if (ch == null) return;
      if (DateTime.now().difference(_lastHeard) > deadAfter) {
        // Silent host: treat it as a drop and start reconnecting.
        _dropChannel(ch);
        if (!_closed && link == ClientLink.online) unawaited(_reconnect());
        return;
      }
      _write({'t': Msg.ping});
    });
  }

  /// Sends one command and waits for the host's verdict.
  Future<CommandOutcome> send(GameCommand command) async {
    if (link != ClientLink.online || _channel == null) {
      return (error: null, fault: NetFault.offline);
    }
    final id = ++_nextId;
    final done = Completer<CommandOutcome>();
    _pending[id] = done;
    _write({'t': Msg.cmd, 'id': id, 'cmd': command.toJson()});
    return done.future.timeout(commandTimeout, onTimeout: () {
      _pending.remove(id);
      return (error: null, fault: NetFault.timeout);
    });
  }

  /// Sits this device as [playerId] (null: just watching). False if taken.
  Future<bool> claimSeat(String? playerId) async {
    if (link != ClientLink.online || _channel == null) return false;
    _seatReply?.complete(false);
    final reply = Completer<bool>();
    _seatReply = reply;
    _write({'t': Msg.claimSeat, 'playerId': playerId});
    return reply.future.timeout(commandTimeout, onTimeout: () {
      if (_seatReply == reply) _seatReply = null;
      return false;
    });
  }

  /// Leaves the table for good.
  Future<void> close() async {
    _closed = true;
    _heartbeat?.cancel();
    final ch = _channel;
    if (ch != null) _dropChannel(ch);
  }
}
