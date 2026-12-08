import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/game_storage.dart';
import '../domain/commands/game_command.dart';
import '../domain/engine/game_engine.dart';
import '../domain/models/board.dart';
import '../domain/models/game_settings.dart';
import '../domain/models/prompt.dart';
import '../net/lan_client.dart';
import '../net/lan_services.dart';
import 'backends.dart';
import 'plus.dart';

export 'backends.dart';
export 'plus.dart';

/// Both name sets of the board. Overridden in `main()` once assets load.
final boardVariantsProvider = Provider<({Board carnet, Board classic})>(
    (_) => throw UnimplementedError());

/// The board as this device names it: Carnet's own street names by default,
/// the classic names on request. Ids and money are identical in both.
final boardProvider = Provider<Board>((ref) {
  final v = ref.watch(boardVariantsProvider);
  return ref.watch(classicNamesProvider) ? v.classic : v.carnet;
});

/// Device preference: show the classic street names.
final classicNamesProvider =
    NotifierProvider<ClassicNamesController, bool>(ClassicNamesController.new);

class ClassicNamesController extends Notifier<bool> {
  @override
  bool build() => ref.read(storageProvider).loadClassicNames();

  void set(bool value) {
    state = value;
    ref.read(storageProvider).saveClassicNames(value);
  }
}

final storageProvider =
    Provider<GameStorage>((_) => throw UnimplementedError());

final engineProvider =
    Provider<GameEngine>((ref) => GameEngine(ref.watch(boardProvider)));

/// Sockets, mDNS and device naming for this platform; tests override it.
final lanServicesProvider =
    Provider<LanServices>((_) => LanServices.platform());

/// This device's role in a LAN game. [GameController] keeps it current.
final netProvider =
    NotifierProvider<NetStatusNotifier, NetStatus>(NetStatusNotifier.new);

class NetStatusNotifier extends Notifier<NetStatus> {
  @override
  NetStatus build() => const NetStatus();

  // ignore: use_setters_to_change_properties
  void set(NetStatus status) => state = status;
}

/// The prompts this device should pop up, in order.
final visiblePromptsProvider = Provider<List<Prompt>>((ref) {
  final prompts = ref.watch(gameProvider.select((s) => s?.state.prompts));
  final net = ref.watch(netProvider);
  if (prompts == null) return const [];
  return prompts.where(net.showsPrompt).toList();
});

final gameProvider =
    NotifierProvider<GameController, GameSession?>(GameController.new);

/// The UI's one entry point to the game, whichever [GameBackend] runs it:
/// this device alone (the default), this device hosting, or a host
/// elsewhere on the network.
class GameController extends Notifier<GameSession?> {
  late GameBackend _backend;

  GameStorage get _storage => ref.read(storageProvider);
  GameEngine get engine => ref.read(engineProvider);
  LanServices get _services => ref.read(lanServicesProvider);

  GameBackend get backend => _backend;

  @override
  GameSession? build() {
    final local = LocalBackend.restore(engine, _storage);
    _backend = local;
    local.onChanged = () => _sync(local);
    ref.onDispose(() => _backend.close());
    return local.session;
  }

  void _attach(GameBackend backend) {
    _backend = backend;
    backend.onChanged = () => _sync(backend);
    _sync(backend);
  }

  void _sync(GameBackend backend) {
    if (!identical(backend, _backend)) return;
    state = backend.session;
    ref.read(netProvider.notifier).set(backend.status);
  }

  LocalBackend? get _local => switch (_backend) {
        LocalBackend b => b,
        HostBackend h => h.local,
        _ => null,
      };

  /// Opens a new game on this device. Romanian Mode needs Carnet Plus or
  /// the free game, which this spends; false if neither is left.
  bool start(List<String> names, GameSettings settings) {
    final local = _local;
    if (local == null) return false;
    if (settings.mode == GameMode.romanian) {
      final plus = ref.read(plusProvider.notifier);
      if (!ref.read(plusProvider).canStartRomanian) return false;
      plus.useTrial();
    }
    local.start(names, settings);
    return true;
  }

  /// Runs one command as a single undoable step (on the host, if joined).
  Future<CommandOutcome> submit(GameCommand command) =>
      _backend.submit(command);

  void undo() => _backend.undo();

  /// Ends the game on this device. A host closes its table first; a
  /// client just leaves.
  Future<void> clear() async {
    if (_backend is ClientBackend) return leave();
    if (_backend is HostBackend) await stopHosting();
    _local?.clear();
  }

  // ---- Hosting ----------------------------------------------------------

  /// Opens this device's game to the LAN. False if it couldn't listen.
  Future<bool> startHosting() async {
    final local = _local;
    if (_backend is! LocalBackend || local == null || local.session == null) {
      return false;
    }
    final host = HostBackend(local, _services);
    try {
      await host.start();
    } catch (_) {
      await host.close();
      local.onChanged = () => _sync(local);
      return false;
    }
    _attach(host);
    return true;
  }

  Future<void> stopHosting() async {
    final host = _backend;
    if (host is! HostBackend) return;
    await host.close();
    _attach(host.local);
  }

  void kick(String peerId) {
    final host = _backend;
    if (host is HostBackend) host.kick(peerId);
  }

  // ---- Joining ----------------------------------------------------------

  /// Joins the table at [address] with [code]. The local game stays saved
  /// on this device, untouched, until [leave]. Null on success.
  Future<JoinError?> join(Uri address, String code) async {
    if (_backend is HostBackend) await stopHosting();
    final services = _services;
    final client = ClientBackend(LanClient(
      uri: address,
      room: code.trim(),
      name: services.deviceName(),
      connector: services.connector,
    ));
    final error = await client.connect();
    if (error != null) {
      await client.close();
      return error;
    }
    final previous = _backend;
    _attach(client);
    await previous.close();
    return null;
  }

  /// Back to this device's own game.
  Future<void> leave() async {
    final client = _backend;
    if (client is! ClientBackend) return;
    final local = LocalBackend.restore(engine, _storage);
    _attach(local);
    await client.close();
  }

  /// Sits this device as [playerId] (null: whole table or spectator).
  /// False if another device holds that seat.
  Future<bool> claimSeat(String? playerId) async {
    final ok = switch (_backend) {
      ClientBackend c => await c.claimSeat(playerId),
      HostBackend h => h.setSeat(playerId),
      _ => false,
    };
    _sync(_backend);
    return ok;
  }

  /// Hides a table notice on this device; the host clears it for all.
  void dismissLocally(int promptId) {
    final client = _backend;
    if (client is ClientBackend) client.dismissLocally(promptId);
  }
}

/// User-chosen language; null follows the device.
final localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.read(storageProvider).loadLocale();
    return code == null ? null : Locale(code);
  }

  void set(Locale? locale) {
    state = locale;
    ref.read(storageProvider).saveLocale(locale?.languageCode);
  }
}
