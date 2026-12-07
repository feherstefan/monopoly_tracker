import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/game_state.dart';
import '../../domain/models/prompt.dart';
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

class _PromptDialog extends ConsumerWidget {
  const _PromptDialog({required this.prompt});
  final Prompt prompt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(gameProvider)?.state;
    final l = context.l10n;
    final pb = Pb.of(context);
    if (s == null) return const SizedBox.shrink();
    final name = s.tryPlayer(prompt.playerId)?.name ?? '';
    final board = ref.watch(boardProvider);

    void resolve(GameStateFn f) {
      if (act(context, ref, f)) Navigator.pop(context);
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
              onPressed: () => resolve(
                  (e, st) => e.romanian.resolveTax(st, p.id, declare: true)),
              child: Text(l.declare(context.money(p.tax))),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: pb.stamp,
                  side: BorderSide(color: pb.stamp, width: 1.5)),
              onPressed: () => resolve(
                  (e, st) => e.romanian.resolveTax(st, p.id, declare: false)),
              child: Text(l.evade),
            ),
          ],
        ),
      AuditPrompt p => (
          header(l.stampAnaf, l.auditTitle, color: pb.storno),
          '${l.auditBody(name, context.money(p.evaded), context.money(p.fine))}\n\n${l.bribeHint}',
          [
            FilledButton(
              onPressed: () => resolve(
                  (e, st) => e.romanian.resolveAudit(st, p.id, bribe: false)),
              child: Text(l.payFine(context.money(p.fine))),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: pb.stamp,
                  side: BorderSide(color: pb.stamp, width: 1.5)),
              onPressed: () => resolve(
                  (e, st) => e.romanian.resolveAudit(st, p.id, bribe: true)),
              child: Text(l.bribe(context.money(p.bribeCost), p.bribeChance)),
            ),
          ],
        ),
      AuditCleanPrompt _ => (
          header(l.stampAnaf, l.auditCleanTitle),
          l.auditCleanBody(name),
          [_ack(context, ref, l.gotIt)],
        ),
      DosarPrompt p => (
          header(l.stampDosar, l.dosarTitle),
          l.dosarBody(
              board.tryGet(p.propertyId)?.name ?? '', context.money(p.fee)),
          [
            FilledButton(
              onPressed: () => resolve(
                  (e, st) => e.romanian.resolveDosar(st, p.id, payStamp: true)),
              child: Text(l.payStamp(context.money(p.fee))),
            ),
            OutlinedButton(
              onPressed: () => resolve((e, st) =>
                  e.romanian.resolveDosar(st, p.id, payStamp: false)),
              child: Text(l.waitRound),
            ),
          ],
        ),
      MacroPrompt _ => (
          header('ROBOR', macroName(l, s.macro!.type).toUpperCase(),
              color: pb.storno),
          macroBody(l, s.macro!.type),
          [_ack(context, ref, l.gotIt)],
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

  Widget _ack(BuildContext context, WidgetRef ref, String label) =>
      FilledButton(
        onPressed: () {
          act(context, ref, (e, GameState st) => st.dismissPrompt(prompt.id));
          Navigator.pop(context);
        },
        child: Text(label),
      );
}
