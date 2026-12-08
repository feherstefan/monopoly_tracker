import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../domain/models/prompt.dart';
import '../../net/protocol.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';

/// Romanian Mode interruptions: tax decisions, ANAF, dosar, macro events.
/// These protect a decision the table must make now, so they are dialogs.
Future<void> showPromptDialog(
    BuildContext context, WidgetRef ref, Prompt prompt) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PromptDialog(prompt: prompt),
  );
}

class _PromptDialog extends ConsumerStatefulWidget {
  const _PromptDialog({required this.prompt});
  final Prompt prompt;

  @override
  ConsumerState<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends ConsumerState<_PromptDialog> {
  bool closed = false;

  Prompt get prompt => widget.prompt;

  /// Closes once, whether resolved here, elsewhere at the table, or undone.
  void close() {
    if (closed || !mounted) return;
    closed = true;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(visiblePromptsProvider, (_, next) {
      if (!next.any((p) => p.id == prompt.id)) Future.microtask(close);
    });
    final s = ref.watch(gameProvider)?.state;
    final l = context.l10n;
    final pb = Pb.of(context);
    if (s == null) return const SizedBox.shrink();
    final name = s.tryPlayer(prompt.playerId)?.name ?? '';
    final board = ref.watch(boardProvider);

    Future<void> resolve(GameCommand command) async {
      if (await act(context, ref, command)) close();
    }

    // The stamp lands on the notice itself, struck across the headline's
    // top corner, the way a clerk stamps a letter.
    Widget header(String stamp, String title, {Color? color}) => Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 56),
              child: Text(title,
                  style:
                      archivo(26, FontWeight.w800, color: pb.ink, height: 1.1)),
            ),
            Positioned(
              top: -14,
              right: -12,
              child: Stamp(stamp,
                  color: (color ?? pb.stamp).withValues(alpha: .8),
                  size: 15,
                  angle: .22),
            ),
          ],
        );

    final (Widget title, String body, List<Widget> actions) = switch (prompt) {
      TaxPrompt p => (
          header(l.stampAnaf, l.taxPromptTitle(name, context.money(p.rent))),
          l.taxPromptBody(context.money(p.tax)),
          [
            FilledButton(
              onPressed: () =>
                  resolve(GameCommand.resolveTax(p.id, declare: true)),
              child: Text(l.declare(context.money(p.tax))),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: pb.stamp,
                  side: BorderSide(color: pb.stamp, width: 1.5)),
              onPressed: () =>
                  resolve(GameCommand.resolveTax(p.id, declare: false)),
              child: Text(l.evade),
            ),
          ],
        ),
      AuditPrompt p => (
          header(l.stampAnaf, l.auditTitle, color: pb.storno),
          '${l.auditBody(name, context.money(p.evaded), context.money(p.fine))}\n\n${l.bribeHint}',
          [
            FilledButton(
              onPressed: () =>
                  resolve(GameCommand.resolveAudit(p.id, bribe: false)),
              child: Text(l.payFine(context.money(p.fine))),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: pb.stamp,
                  side: BorderSide(color: pb.stamp, width: 1.5)),
              onPressed: () =>
                  resolve(GameCommand.resolveAudit(p.id, bribe: true)),
              child: Text(l.bribe(context.money(p.bribeCost), p.bribeChance)),
            ),
          ],
        ),
      AuditCleanPrompt _ => (
          header(l.stampAnaf, l.auditCleanTitle),
          l.auditCleanBody(name),
          [_ack(l.gotIt)],
        ),
      DosarPrompt p => (
          header(l.stampDosar, l.dosarTitle),
          l.dosarBody(
              board.tryGet(p.propertyId)?.name ?? '', context.money(p.fee)),
          [
            FilledButton(
              onPressed: () =>
                  resolve(GameCommand.resolveDosar(p.id, payStamp: true)),
              child: Text(l.payStamp(context.money(p.fee))),
            ),
            OutlinedButton(
              onPressed: () =>
                  resolve(GameCommand.resolveDosar(p.id, payStamp: false)),
              child: Text(l.waitRound),
            ),
          ],
        ),
      MacroPrompt _ => (
          header('ROBOR', macroName(l, s.macro!.type).toUpperCase(),
              color: pb.storno),
          macroBody(l, s.macro!.type),
          [_ack(l.gotIt)],
        ),
    };

    return AlertDialog(
      title: title,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Text(body),
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        SizedBox(
          width: double.maxFinite,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                actions[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Acknowledges a notice. A client hides a table-wide notice just for
  /// itself; the host (or a lone device) clears it for everyone.
  Widget _ack(String label) => FilledButton(
        onPressed: () async {
          final net = ref.read(netProvider);
          if (net.isClient && isTablePrompt(prompt)) {
            ref.read(gameProvider.notifier).dismissLocally(prompt.id);
            close();
            return;
          }
          if (await act(context, ref, GameCommand.dismissPrompt(prompt.id))) {
            close();
          }
        },
        child: Text(label),
      );
}
