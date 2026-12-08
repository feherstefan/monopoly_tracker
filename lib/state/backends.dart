import 'dart:async';
import 'dart:math';

import '../data/game_storage.dart';
import '../domain/commands/game_command.dart';
import '../domain/engine/game_engine.dart';
import '../domain/engine/rule_error.dart';
import '../domain/models/game_settings.dart';
import '../domain/models/game_state.dart';
import '../domain/models/ledger_entry.dart';
import '../domain/models/prompt.dart';
import '../net/lan_client.dart';
import '../net/lan_discovery.dart';
import '../net/lan_host.dart';
import '../net/lan_services.dart';
import '../net/protocol.dart';

export '../net/lan_host.dart' show CommandOutcome, PeerInfo;

/// A running game as this device sees it, plus its undo history.
class GameSession {
  const GameSession({
    required this.state,
    this.undoStack = const [],
    this.struck = const [],
    this.hostCanUndo = false,
  });

  final GameState state;

  /// Snapshots before each action, oldest first. Empty on a client.
  final List<GameState> undoStack;

  /// Lines just removed by Undo, shown struck through with a STORNO stamp
  /// until the next action. Never persisted.
  final List<LedgerEntry> struck;

  /// On a client: whether the host could undo the latest line.
  final bool hostCanUndo;

  bool get canUndo => undoStack.isNotEmpty;

  /// The newest line can still be undone by someone at the table.
  bool get latestUndoable => canUndo || hostCanUndo;
}

enum NetRole { local, host, client }

enum LinkState { idle, connecting, online, reconnecting, failed }

/// This device's place in a LAN game, for the UI.
class NetStatus {
  const NetStatus({
    this.role = NetRole.local,
    this.link = LinkState.idle,
    this.addresses = const [],
    this.roomCode,
    this.hostAddress,
    this.peers = const [],
    this.mySeat,
    this.takenSeats = const {},
    this.error,
    this.dismissed = const {},
  });

  final NetRole role;
  final LinkState link;

  /// Host: `ip:port` for every LAN interface, best guess first.
  final List<String> addresses;

  /// Host: the 4-digit code devices must type.
  final String? roomCode;

  /// Client: the address joined.
  final String? hostAddress;

  /// Host: the devices at the table.
  final List<PeerInfo> peers;

  /// The player this device sits as. Null: the whole table (local and an
  /// unseated host) or a spectator (an unseated client).
  final String? mySeat;

  /// Seats other devices hold.
  final Set<String> takenSeats;

  /// Client: why the connection failed.
  final JoinError? error;

  /// Client: table notices this device already acknowledged.
  final Set<int> dismissed;

  bool get isClient => role == NetRole.client;
  bool get isHost => role == NetRole.host;
  int get onlineDevices => peers.where((p) => p.online).length;

  /// Whether this device may show [playerId]'s hidden Romanian stats.
  bool showsSecretsOf(String playerId) => switch (role) {
        NetRole.local => true,
        NetRole.host => mySeat == null || mySeat == playerId,
        NetRole.client => mySeat == playerId,
      };

  /// Whether [p] pops up on this device. A decision goes to the device
  /// seated as its player; when none is connected, the host takes it.
  /// Table notices show everywhere.
  bool showsPrompt(Prompt p) {
    switch (role) {
      case NetRole.local:
        return true;
      case NetRole.client:
        if (isTablePrompt(p)) return !dismissed.contains(p.id);
        return p.playerId == mySeat;
      case NetRole.host:
        if (isTablePrompt(p) || p.playerId == mySeat) return true;
        return !peers.any((d) => d.online && d.seat == p.playerId);
    }
  }
}

/// Where the UI's commands go: this device, this device serving others,
/// or a host elsewhere on the network.
abstract class GameBackend {
  GameSession? get session;
  NetStatus get status;

  /// Called after [session] or [status] changes.
  void Function()? onChanged;

  /// Runs [command]. Both fields null means it ran.
  Future<CommandOutcome> submit(GameCommand command);

  /// Steps back one action. No-op where undo isn't allowed.
  void undo();

  Future<void> close();
}

const CommandOutcome _ok = (error: null, fault: null);

/// Single-device play: the engine runs here, every step is undoable and
/// saved on the device.
class LocalBackend implements GameBackend {
  LocalBackend({required this.engine, this.storage, GameSession? session})
      : _session = session;

  /// Picks up the game saved on this device, if any.
  factory LocalBackend.restore(GameEngine engine, GameStorage storage) {
    final saved = storage.loadGame();
    return LocalBackend(
      engine: engine,
      storage: storage,
      session: saved == null
          ? null
          : GameSession(state: saved.state, undoStack: saved.undo),
    );
  }

  static const undoDepth = 200;

  final GameEngine engine;

  /// Null keeps the game in memory only (tests).
  final GameStorage? storage;
  GameSession? _session;

  @override
  void Function()? onChanged;

  @override
  GameSession? get session => _session;

  @override
  NetStatus get status => const NetStatus();

  void start(List<String> names, GameSettings settings) => _set(
      GameSession(state: engine.newGame(names: names, settings: settings)));

  /// Runs [command] as one undoable step and returns the rule that refused
  /// it, if any. Other errors (unknown ids) propagate.
  RuleError? applyNow(GameCommand command) {
    final session = _session;
    if (session == null) return null;
    try {
      final next = command.apply(engine, session.state);
      final stack = [...session.undoStack, session.state];
      _set(GameSession(
        state: next,
        undoStack: stack.length > undoDepth
            ? stack.sublist(stack.length - undoDepth)
            : stack,
      ));
      return null;
    } on RuleException catch (e) {
      return e.error;
    }
  }

  @override
  Future<CommandOutcome> submit(GameCommand command) async {
    try {
      final error = applyNow(command);
      return error == null ? _ok : (error: error, fault: null);
    } catch (_) {
      return (error: null, fault: NetFault.failed);
    }
  }

  @override
  void undo() {
    final session = _session;
    if (session == null || !session.canUndo) return;
    final previous = session.undoStack.last;
    final removed =
        session.state.ledger.where((e) => e.seq > previous.seq).toList();
    _set(GameSession(
      state: previous,
      undoStack: session.undoStack.sublist(0, session.undoStack.length - 1),
      struck: [...removed, ...session.struck].take(6).toList(),
    ));
  }

  void clear() {
    _session = null;
    storage?.clearGame();
    onChanged?.call();
  }

  void _set(GameSession session) {
    _session = session;
    storage?.saveGame(session.state, session.undoStack);
    onChanged?.call();
  }

  @override
  Future<void> close() async => onChanged = null;
}

/// Hosting: the local game, served to other devices on the LAN. Their
/// commands run through the same undoable, persisted path as this
/// device's own taps.
class HostBackend implements GameBackend {
  HostBackend(
    this.local,
    this.services, {
    Random? random,
    this.port = defaultLanPort,
    this.heartbeat = const Duration(seconds: 4),
    this.deadAfter = const Duration(seconds: 15),
  }) : _random = random ?? Random.secure();

  final LocalBackend local;
  final LanServices services;
  final int port;
  final Duration heartbeat;
  final Duration deadAfter;
  final Random _random;

  LanHost? _lan;
  LanServerBinding? _binding;
  LanAdvertiser? _advertiser;
  List<String> _addresses = const [];
  int? _boundPort;

  @override
  void Function()? onChanged;

  /// The port actually bound.
  int? get boundPort => _boundPort;
  LanHost? get lan => _lan;

  @override
  GameSession? get session => local.session;

  @override
  NetStatus get status {
    final lan = _lan;
    return NetStatus(
      role: NetRole.host,
      link: lan == null ? LinkState.connecting : LinkState.online,
      addresses: _addresses,
      roomCode: lan?.roomCode,
      peers: lan?.peers ?? const [],
      mySeat: lan?.hostSeat,
      takenSeats: lan?.clientSeats ?? const {},
    );
  }

  /// Opens the table. Throws if the platform can't listen.
  Future<void> start() async {
    if (local.session == null) {
      throw StateError('Start a game before hosting it');
    }
    final lan = LanHost(
      roomCode: newRoomCode(_random),
      snapshot: () {
        final s = local.session!;
        return HostSnapshot(
            state: s.state, canUndo: s.canUndo, struck: s.struck);
      },
      onCommand: (c) {
        final error = local.applyNow(c);
        if (error != null) throw RuleException(error);
      },
      onPeersChanged: () => onChanged?.call(),
      heartbeat: heartbeat,
      deadAfter: deadAfter,
    );
    final LanServerBinding binding;
    try {
      binding = await services.bind(port: port, onPeer: lan.attach);
    } catch (_) {
      await lan.close();
      rethrow;
    }
    _lan = lan;
    _binding = binding;
    _boundPort = binding.port;
    local.onChanged = () {
      if (local.session != null) lan.broadcast();
      onChanged?.call();
    };
    _addresses = [
      for (final ip in await services.localAddresses()) '$ip:${binding.port}'
    ];
    final advertiser = services.advertiser();
    _advertiser = advertiser;
    unawaited(advertiser.start(
        name: 'Carnet · ${services.deviceName()}', port: binding.port));
    onChanged?.call();
  }

  /// Sits the host device as [seat] (null: the whole table).
  bool setSeat(String? seat) => _lan?.setHostSeat(seat) ?? false;

  void kick(String peerId) => _lan?.kick(peerId);

  @override
  Future<CommandOutcome> submit(GameCommand command) => local.submit(command);

  @override
  void undo() => local.undo();

  @override
  Future<void> close() async {
    local.onChanged = null;
    await _advertiser?.stop();
    await _lan?.close();
    await _binding?.close();
    _lan = null;
    _binding = null;
    onChanged = null;
  }
}

/// Joined to a host: commands go over the network, the state shown is the
/// host's (redacted for this seat), and nothing is saved on this device.
class ClientBackend implements GameBackend {
  ClientBackend(this.client) {
    client.onChanged = _onClientChanged;
  }

  final LanClient client;
  GameSession? _session;
  GameState? _mirrored;
  Set<int> _dismissed = const {};

  @override
  void Function()? onChanged;

  @override
  GameSession? get session => _session;

  @override
  NetStatus get status => NetStatus(
        role: NetRole.client,
        link: switch (client.link) {
          ClientLink.connecting => LinkState.connecting,
          ClientLink.online => LinkState.online,
          ClientLink.reconnecting => LinkState.reconnecting,
          ClientLink.failed => LinkState.failed,
        },
        hostAddress: '${client.uri.host}:${client.uri.port}',
        mySeat: client.seat,
        takenSeats: {...client.taken}..remove(client.seat),
        error: client.error,
        dismissed: _dismissed,
      );

  void _onClientChanged() {
    final s = client.state;
    if (s != null) {
      if (!identical(s, _mirrored) ||
          _session?.hostCanUndo != client.hostCanUndo ||
          !identical(_session?.struck, client.struck)) {
        _mirrored = s;
        _session = GameSession(
            state: s, struck: client.struck, hostCanUndo: client.hostCanUndo);
      }
      // Forget acknowledgements of notices the host already cleared.
      final live = {for (final p in s.prompts) p.id};
      if (_dismissed.any((id) => !live.contains(id))) {
        _dismissed = _dismissed.where(live.contains).toSet();
      }
    }
    onChanged?.call();
  }

  /// Connects and waits for the first state. Null on success.
  Future<JoinError?> connect(
      {Duration firstState = const Duration(seconds: 8)}) async {
    final error = await client.connect();
    if (error != null) return error;
    if (client.state != null) return null;
    final deadline = DateTime.now().add(firstState);
    while (client.state == null) {
      if (DateTime.now().isAfter(deadline) ||
          client.link == ClientLink.failed) {
        return client.error ?? JoinError.timeout;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    return null;
  }

  Future<bool> claimSeat(String? playerId) => client.claimSeat(playerId);

  /// Hides a table notice on this device only.
  void dismissLocally(int promptId) {
    _dismissed = {..._dismissed, promptId};
    onChanged?.call();
  }

  @override
  Future<CommandOutcome> submit(GameCommand command) => client.send(command);

  /// Only the host undoes.
  @override
  void undo() {}

  @override
  Future<void> close() async {
    onChanged = null;
    client.onChanged = null;
    await client.close();
  }
}
