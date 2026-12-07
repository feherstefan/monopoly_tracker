import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/game_storage.dart';
import '../domain/engine/game_engine.dart';
import '../domain/engine/rule_error.dart';
import '../domain/models/board.dart';
import '../domain/models/game_settings.dart';
import '../domain/models/game_state.dart';
import '../domain/models/ledger_entry.dart';

/// Overridden in `main()` once the board asset and preferences are loaded.
final boardProvider = Provider<Board>((_) => throw UnimplementedError());
final storageProvider =
    Provider<GameStorage>((_) => throw UnimplementedError());

final engineProvider =
    Provider<GameEngine>((ref) => GameEngine(ref.watch(boardProvider)));

/// A running game plus its undo history.
class GameSession {
  const GameSession({
    required this.state,
    this.undoStack = const [],
    this.struck = const [],
  });

  final GameState state;

  /// Snapshots before each action, oldest first.
  final List<GameState> undoStack;

  /// Lines just removed by Undo, shown struck through with a STORNO stamp
  /// until the next action. Never persisted.
  final List<LedgerEntry> struck;

  bool get canUndo => undoStack.isNotEmpty;
}

final gameProvider =
    NotifierProvider<GameController, GameSession?>(GameController.new);

class GameController extends Notifier<GameSession?> {
  static const _undoDepth = 200;

  GameStorage get _storage => ref.read(storageProvider);
  GameEngine get engine => ref.read(engineProvider);

  @override
  GameSession? build() {
    final saved = _storage.loadGame();
    if (saved == null) return null;
    return GameSession(state: saved.state, undoStack: saved.undo);
  }

  void start(List<String> names, GameSettings settings) {
    _set(GameSession(state: engine.newGame(names: names, settings: settings)));
  }

  /// Runs one engine transition as a single undoable step.
  /// Returns the rule that refused it, or null on success.
  RuleError? apply(GameState Function(GameEngine e, GameState s) action) {
    final session = state;
    if (session == null) return null;
    try {
      final next = action(engine, session.state);
      final stack = [...session.undoStack, session.state];
      _set(GameSession(
        state: next,
        undoStack: stack.length > _undoDepth
            ? stack.sublist(stack.length - _undoDepth)
            : stack,
      ));
      return null;
    } on RuleException catch (e) {
      return e.error;
    }
  }

  void undo() {
    final session = state;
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
    state = null;
    _storage.clearGame();
  }

  void _set(GameSession session) {
    state = session;
    _storage.saveGame(session.state, session.undoStack);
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
