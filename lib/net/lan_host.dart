import 'dart:async';

import '../domain/commands/game_command.dart';
import '../domain/engine/rule_error.dart';
import '../domain/models/game_state.dart';
import '../domain/models/ledger_entry.dart';
import 'protocol.dart';

/// One accepted connection, whatever carries it (dart:io WebSocket in the
/// app, an in-memory pair in tests).
abstract class PeerSocket {
  /// Incoming text frames. Completes when the connection closes.
  Stream<Object?> get frames;

  void send(String frame);

  Future<void> close();

  /// Remote IP, for the host's device list.
  String get remoteAddress;
}

/// What the host currently publishes.
class HostSnapshot {
  const HostSnapshot(
      {required this.state, required this.canUndo, this.struck = const []});
  final GameState state;
  final bool canUndo;
  final List<LedgerEntry> struck;
}

/// A device at the host's table.
class PeerInfo {
  const PeerInfo({
    required this.id,
    required this.name,
    required this.online,
    this.seat,
    this.address = '',
  });

  final String id;
  final String name;
  final String? seat;
  final bool online;
  final String address;
}

/// Outcome of a command the host ran for a device.
typedef CommandOutcome = ({RuleError? error, NetFault? fault});

class _Peer {
  _Peer(this.id, this.clientId, this.name, this.address);
  final String id;
  final String clientId;
  String name;
  String address;
  String? seat;
  PeerSocket? socket;
  DateTime lastSeen = DateTime.now();
  bool get online => socket != null;

  PeerInfo get info => PeerInfo(
      id: id, name: name, seat: seat, online: online, address: address);
}

/// The host side of protocol v1, independent of the transport.
///
/// It authenticates devices by room code, keeps their seats across
/// reconnects, runs their commands through [onCommand] (the host's own
/// undoable, persisted path), and publishes a per-seat redacted state.
class LanHost {
  LanHost({
    required this.roomCode,
    required this.snapshot,
    required this.onCommand,
    this.onPeersChanged,
    this.heartbeat = const Duration(seconds: 4),
    this.deadAfter = const Duration(seconds: 15),
    this.helloTimeout = const Duration(seconds: 10),
  }) {
    _watchdog = Timer.periodic(heartbeat, (_) => _reap());
  }

  final String roomCode;
  final HostSnapshot Function() snapshot;

  /// Runs a command on the host. Throws `RuleException` when refused.
  final void Function(GameCommand command) onCommand;
  final void Function()? onPeersChanged;
  final Duration heartbeat;
  final Duration deadAfter;
  final Duration helloTimeout;

  final List<_Peer> _peers = [];
  final Set<String> _banned = {};
  late final Timer _watchdog;
  int _nextPeer = 0;
  bool _closed = false;
  String? _hostSeat;

  List<PeerInfo> get peers => [for (final p in _peers) p.info];

  /// The seat the host device itself plays, if any.
  String? get hostSeat => _hostSeat;

  /// Seats held by connected devices (not counting the host's own).
  Set<String> get clientSeats => {
        for (final p in _peers)
          if (p.online && p.seat != null) p.seat!,
      };

  Set<String> get _taken => {...clientSeats, if (_hostSeat != null) _hostSeat!};

  /// Lets the host device sit as [seat]. False if a device holds it.
  bool setHostSeat(String? seat) {
    if (seat != null && clientSeats.contains(seat)) return false;
    _hostSeat = seat;
    if (seat != null) {
      for (final p in _peers) {
        if (!p.online && p.seat == seat) p.seat = null;
      }
    }
    _sendRosters();
    onPeersChanged?.call();
    return true;
  }

  /// Takes over a new connection.
  void attach(PeerSocket socket) {
    if (_closed) {
      socket.close();
      return;
    }
    _Peer? peer;
    final deadline = Timer(helloTimeout, () {
      if (peer == null) socket.close();
    });
    socket.frames.listen(
      (frame) {
        final m = decodeMsg(frame);
        if (m == null) return;
        final current = peer;
        if (current == null) {
          if (m['t'] == Msg.hello) {
            deadline.cancel();
            peer = _hello(socket, m);
          }
          return;
        }
        if (current.socket != socket) return; // superseded by a reconnect
        current.lastSeen = DateTime.now();
        _handle(current, m);
      },
      onDone: () {
        deadline.cancel();
        final p = peer;
        if (p != null && p.socket == socket) {
          p.socket = null;
          _sendRosters();
          onPeersChanged?.call();
        }
      },
      onError: (Object _) {},
      cancelOnError: false,
    );
  }

  void _send(PeerSocket? socket, Map<String, Object?> m) {
    if (socket == null) return;
    try {
      socket.send(encodeMsg(m));
    } catch (_) {
      // The socket died mid-send; its onDone marks the peer offline.
    }
  }

  void _reject(PeerSocket socket, RejectReason reason) {
    _send(socket, {'t': Msg.reject, 'reason': reason.name});
    socket.close();
  }

  bool _seatExists(String id) => snapshot().state.tryPlayer(id) != null;

  bool _seatFree(String id, _Peer self) =>
      _seatExists(id) &&
      id != _hostSeat &&
      !_peers.any((p) => p != self && p.online && p.seat == id);

  void _takeSeat(_Peer self, String? id) {
    if (id != null) {
      for (final p in _peers) {
        if (p != self && p.seat == id) p.seat = null; // offline holder
      }
    }
    self.seat = id;
  }

  _Peer? _hello(PeerSocket socket, Map<String, dynamic> m) {
    if (m['proto'] != protocolVersion) {
      _reject(socket, RejectReason.protocol);
      return null;
    }
    final clientId = m['clientId'];
    if (clientId is! String || clientId.isEmpty) {
      _reject(socket, RejectReason.protocol);
      return null;
    }
    if (m['room'] != roomCode) {
      _reject(socket, RejectReason.badRoom);
      return null;
    }
    if (_banned.contains(clientId)) {
      _reject(socket, RejectReason.kicked);
      return null;
    }
    final name = m['name'] is String && (m['name'] as String).trim().isNotEmpty
        ? (m['name'] as String).trim()
        : 'Device';

    var peer = _peers.where((p) => p.clientId == clientId).firstOrNull;
    if (peer == null) {
      peer = _Peer('d${++_nextPeer}', clientId, name, socket.remoteAddress);
      _peers.add(peer);
    } else {
      final old = peer.socket;
      peer
        ..name = name
        ..address = socket.remoteAddress;
      peer.socket = socket;
      old?.close();
    }
    peer
      ..socket = socket
      ..lastSeen = DateTime.now();

    // Resume the seat this device held, else take the one it asks for.
    final wanted = m['seat'];
    if (peer.seat != null && !_seatFree(peer.seat!, peer)) peer.seat = null;
    if (peer.seat == null && wanted is String && _seatFree(wanted, peer)) {
      _takeSeat(peer, wanted);
    }

    _send(socket, {
      't': Msg.welcome,
      'proto': protocolVersion,
      'peerId': peer.id,
      'seat': peer.seat,
      'taken': _taken.toList(),
    });
    _sendState(peer, snapshot());
    _sendRosters();
    onPeersChanged?.call();
    return peer;
  }

  void _handle(_Peer peer, Map<String, dynamic> m) {
    switch (m['t']) {
      case Msg.ping:
        _send(peer.socket, {'t': Msg.pong});
      case Msg.claimSeat:
        final id = m['playerId'];
        final ok = id == null || (id is String && _seatFree(id, peer));
        if (ok) _takeSeat(peer, id as String?);
        _send(peer.socket, {'t': Msg.seat, 'ok': ok, 'playerId': peer.seat});
        if (ok) {
          _sendState(peer, snapshot());
          _sendRosters();
          onPeersChanged?.call();
        }
      case Msg.cmd:
        final id = m['id'];
        final outcome = _run(peer, m['cmd']);
        _send(peer.socket, {
          't': Msg.result,
          'id': id,
          if (outcome.error != null) 'error': outcome.error!.name,
          if (outcome.fault != null) 'fault': outcome.fault!.name,
        });
    }
  }

  CommandOutcome _run(_Peer peer, Object? json) {
    final GameCommand command;
    try {
      command = GameCommand.fromJson(json);
    } on UnknownCommandException {
      return (error: null, fault: NetFault.unknownCommand);
    } on CommandFormatException {
      return (error: null, fault: NetFault.malformed);
    }
    final fault = _authorize(command, peer.seat, snapshot().state);
    if (fault != null) return (error: null, fault: fault);
    try {
      onCommand(command);
      return (error: null, fault: null);
    } on RuleException catch (e) {
      return (error: e.error, fault: null);
    } catch (_) {
      return (error: null, fault: NetFault.failed);
    }
  }

  /// A device answers only its own seat's decisions. Table-wide notices
  /// (macro events) are acknowledged on each device locally, and cleared
  /// for everyone by the host.
  static NetFault? _authorize(GameCommand c, String? seat, GameState s) {
    final id = c.promptId;
    if (id == null) return null;
    final prompt = s.prompts.where((p) => p.id == id).firstOrNull;
    if (prompt == null) return null; // the engine reports promptMissing
    if (isTablePrompt(prompt)) return NetFault.forbidden;
    if (prompt.playerId != seat) return NetFault.forbidden;
    return null;
  }

  void _sendState(_Peer peer, HostSnapshot snap) {
    _send(peer.socket, {
      't': Msg.state,
      'state': redactFor(snap.state, peer.seat).toJson(),
      'canUndo': snap.canUndo,
      'struck': [
        for (final e in redactLedger(snap.struck, peer.seat)) e.toJson()
      ],
    });
  }

  void _sendRosters() {
    final taken = _taken.toList();
    for (final p in _peers) {
      if (p.online) {
        _send(p.socket, {'t': Msg.roster, 'taken': taken, 'you': p.seat});
      }
    }
  }

  /// Publishes the current state to every connected device.
  void broadcast() {
    if (_closed) return;
    final snap = snapshot();
    // A seat that left the game (e.g. a reset) frees up.
    var seatsChanged = false;
    for (final p in _peers) {
      if (p.seat != null && snap.state.tryPlayer(p.seat!) == null) {
        p.seat = null;
        seatsChanged = true;
      }
    }
    for (final p in _peers) {
      if (p.online) _sendState(p, snap);
    }
    if (seatsChanged) {
      _sendRosters();
      onPeersChanged?.call();
    }
  }

  /// Disconnects a device and refuses it until the table closes.
  void kick(String peerId) {
    final peer = _peers.where((p) => p.id == peerId).firstOrNull;
    if (peer == null) return;
    _banned.add(peer.clientId);
    _peers.remove(peer);
    final socket = peer.socket;
    peer.socket = null;
    if (socket != null) _reject(socket, RejectReason.kicked);
    _sendRosters();
    onPeersChanged?.call();
  }

  void _reap() {
    final now = DateTime.now();
    for (final p in _peers) {
      final socket = p.socket;
      if (socket != null && now.difference(p.lastSeen) > deadAfter) {
        p.socket = null;
        socket.close();
        _sendRosters();
        onPeersChanged?.call();
      }
    }
  }

  /// Tells every device the table closed, then disconnects them.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _watchdog.cancel();
    final sockets = [
      for (final p in _peers)
        if (p.socket != null) p.socket!
    ];
    for (final p in _peers) {
      p.socket = null;
    }
    for (final s in sockets) {
      _send(s, {'t': Msg.closed});
    }
    await Future.wait([for (final s in sockets) s.close()]);
  }
}
