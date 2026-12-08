import 'package:flutter/material.dart';

import '../../domain/models/board.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/ledger_entry.dart';
import '../format/format.dart';
import '../format/ledger_text.dart';
import '../theme/passbook_theme.dart';
import 'paper.dart';

/// One printed passbook row: round, what happened, its proof, the amount,
/// and the teller stamp. The newest line prints in and its stamp lands;
/// a struck line carries a red STORNO.
class PassbookLine extends StatefulWidget {
  const PassbookLine({
    super.key,
    required this.entry,
    required this.state,
    required this.board,
    this.fresh = false,
    this.struck = false,
  });

  final LedgerEntry entry;
  final GameState state;
  final Board board;
  final bool fresh;
  final bool struck;

  @override
  State<PassbookLine> createState() => _PassbookLineState();
}

class _PassbookLineState extends State<PassbookLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.fresh || widget.struck ? 0 : 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 1;
    } else if (_c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final l = context.l10n;
    final t = LedgerText.of(context, widget.state, widget.board, widget.entry);
    final struck = widget.struck;

    final sign = switch (t.flow) {
      MoneyFlow.toBank => '−',
      MoneyFlow.fromBank => '+',
      _ => '',
    };
    final amountColor = struck
        ? pb.storno
        : t.flow == MoneyFlow.fromBank
            ? pb.credit
            : t.flow == MoneyFlow.none
                ? pb.inkMuted
                : pb.ink;
    final showAmount = t.flow != MoneyFlow.none;

    final stampLabelText = struck
        ? l.stampStorno
        : (t.stamp == null ? null : stampLabel(l, t.stamp!));
    final stampColor = struck ? pb.storno : pb.stamp;

    // Print-in: the row slides down out of the printer head and inks in;
    // then the stamp drops onto it.
    final print = CurvedAnimation(
        parent: _c, curve: const Interval(0, .45, curve: Curves.easeOutCubic));
    final stampIn = CurvedAnimation(
        parent: _c, curve: const Interval(.4, 1, curve: Curves.easeOutBack));

    final strike = struck ? TextDecoration.lineThrough : null;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: Border(
            bottom:
                BorderSide(color: pb.rule, width: 1, style: BorderStyle.solid)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text('R${widget.entry.round}',
                style: ledgerMono(12, color: pb.inkMuted)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.title,
                    style:
                        ledgerMono(13, weight: FontWeight.w600, color: pb.ink)
                            .copyWith(
                                decoration: strike,
                                decorationColor: pb.storno,
                                decorationThickness: 2)),
                if (t.proof != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(t.proof!,
                        style: ledgerMono(11.5, color: pb.inkMuted)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (showAmount)
                Text('$sign${context.money(t.amount)}',
                    textAlign: TextAlign.right,
                    style: ledgerMono(14,
                            weight: FontWeight.w600, color: amountColor)
                        .copyWith(
                            decoration: strike,
                            decorationColor: pb.storno,
                            decorationThickness: 2)),
              if (stampLabelText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 5, right: 2),
                  child: FadeTransition(
                    opacity: stampIn,
                    child: ScaleTransition(
                      scale: Tween(begin: 1.6, end: 1.0).animate(stampIn),
                      child: Stamp(stampLabelText,
                          color: stampColor.withValues(alpha: .85), size: 9.5),
                    ),
                  ),
                ),
            ]),
          ),
        ],
      ),
    );

    return SizeTransition(
      sizeFactor: print,
      axisAlignment: -1,
      child: FadeTransition(opacity: print, child: row),
    );
  }
}
