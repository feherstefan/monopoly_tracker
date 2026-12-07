import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/engine/game_engine.dart';
import '../domain/models/game_state.dart';
import '../state/game_controller.dart';
import 'format/format.dart';

typedef GameStateFn = GameState Function(GameEngine e, GameState s);

/// Runs one engine action as an undoable step. On refusal, explains why in
/// a snackbar and returns false so the caller can keep its sheet open.
bool act(BuildContext context, WidgetRef ref,
    GameState Function(GameEngine e, GameState s) action) {
  final error = ref.read(gameProvider.notifier).apply(action);
  if (error == null) return true;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
      SnackBar(content: Text(ruleErrorText(context.l10n, error))));
  return false;
}

/// Toast after a successful move, with Undo.
void announce(BuildContext context, WidgetRef ref, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(message),
    action: SnackBarAction(
      label: context.l10n.undo,
      onPressed: () => ref.read(gameProvider.notifier).undo(),
    ),
  ));
}

/// The running game; screens only render inside a session.
GameState watchGame(WidgetRef ref) => ref.watch(gameProvider)!.state;
