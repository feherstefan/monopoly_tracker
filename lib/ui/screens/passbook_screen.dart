import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/ledger_entry.dart';
import '../../state/game_controller.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/passbook_line.dart';

/// The full transaction log, newest first, grouped by round. Lines just
/// undone sit on top, struck through with a STORNO stamp.
class PassbookScreen extends ConsumerWidget {
  const PassbookScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameProvider)!;
    final client = ref.watch(netProvider).isClient;
    final s = session.state;
    final board = ref.watch(boardProvider);
    final pb = Pb.of(context);
    final l = context.l10n;
    final lines = s.ledger.reversed.toList();
    final newest = s.ledger.isEmpty ? -1 : s.ledger.last.seq;

    final items = <Widget>[
      if (session.struck.isNotEmpty) const SizedBox(height: 14),
      for (final e in session.struck)
        PassbookLine(
            key: ValueKey('x${e.seq}'),
            entry: e,
            state: s,
            board: board,
            struck: true),
    ];
    int? round;
    for (final LedgerEntry e in lines) {
      if (e.round != round) {
        round = e.round;
        items.add(Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 4),
          child: Container(
            padding: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2))),
            child:
                Text(l.roundN(e.round).toUpperCase(), style: caps(pb.inkMuted)),
          ),
        ));
      }
      items.add(PassbookLine(
        key: ValueKey(e.seq),
        entry: e,
        state: s,
        board: board,
        fresh: e.seq == newest && session.latestUndoable,
      ));
    }

    if (lines.length <= 1 && session.struck.isEmpty) {
      items.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(l.emptyPassbook,
            textAlign: TextAlign.center,
            style: archivo(15.5, FontWeight.w500,
                color: pb.inkMuted, height: 1.4)),
      ));
    }

    return Column(children: [
      if (embedded)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
          child: Row(children: [
            Expanded(
                child: Text(l.navPassbook,
                    style: archivo(20, FontWeight.w800, color: pb.ink))),
            TextButton.icon(
              onPressed: session.canUndo
                  ? () => ref.read(gameProvider.notifier).undo()
                  : null,
              icon: const Icon(Icons.undo),
              label: Text(client ? l.undoHostOnly : l.undoLast),
            ),
          ]),
        )
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: pb.storno,
                side: BorderSide(
                    color: session.canUndo ? pb.storno : pb.rule, width: 1.5),
              ),
              onPressed: session.canUndo
                  ? () => ref.read(gameProvider.notifier).undo()
                  : null,
              icon: const Icon(Icons.undo),
              label: Text(client
                  ? l.undoHostOnly
                  : session.canUndo
                      ? l.undoLast
                      : l.nothingToUndo),
            ),
          ),
        ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: items,
        ),
      ),
    ]);
  }
}
