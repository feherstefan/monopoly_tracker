import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/commands/game_command.dart';
import '../domain/models/game_state.dart';
import '../state/game_controller.dart';
import 'format/format.dart';

/// Runs one bank command as an undoable step, here or on the host. On
/// refusal, explains why in a snackbar and returns false so the caller can
/// keep its sheet open.
Future<bool> act(
    BuildContext context, WidgetRef ref, GameCommand command) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;
  final outcome = await ref.read(gameProvider.notifier).submit(command);
  final error = outcome.error, fault = outcome.fault;
  if (error == null && fault == null) return true;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
      content: Text(
          error != null ? ruleErrorText(l, error) : netFaultText(l, fault!))));
  return false;
}

/// Toast after a successful move, with Undo where this device may undo.
void announce(BuildContext context, WidgetRef ref, String message) {
  final messenger = ScaffoldMessenger.of(context);
  final canUndo = !ref.read(netProvider).isClient;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(message),
    action: canUndo
        ? SnackBarAction(
            label: context.l10n.undo,
            onPressed: () => ref.read(gameProvider.notifier).undo(),
          )
        : null,
  ));
}

/// The running game; screens only render inside a session.
GameState watchGame(WidgetRef ref) => ref.watch(gameProvider)!.state;
