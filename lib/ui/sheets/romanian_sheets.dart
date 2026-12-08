import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../domain/engine/romanian_rules.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/ledger_entry.dart';
import '../../domain/models/loan.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'common.dart';

/// Cămătar loans and player-to-player loans for one borrower.
class LoansSheet extends ConsumerStatefulWidget {
  const LoansSheet({super.key, required this.playerId});
  final String playerId;

  @override
  ConsumerState<LoansSheet> createState() => _LoansSheetState();
}

class _LoansSheetState extends ConsumerState<LoansSheet> {
  final borrowAmount = TextEditingController();
  final repayAmount = TextEditingController();
  final p2pAmount = TextEditingController();
  final p2pRate = TextEditingController(text: '10');
  String? lender;

  @override
  void dispose() {
    for (final c in [borrowAmount, repayAmount, p2pAmount, p2pRate]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final engine = ref.watch(engineProvider);
    final eco = engine.economy;
    final l = context.l10n;
    final pb = Pb.of(context);
    final me = widget.playerId;
    final camatar = s.camatarLoanOf(me);
    final cap = engine.romanian.camatarCap(s, me);
    final myLoans =
        s.loans.where((x) => x.borrowerId == me || x.lenderId == me).toList();

    return SheetScaffold(
      title: l.camatar,
      subtitle: l.camatarDesc,
      children: [
        if (camatar == null) ...[
          FieldLabel(l.camatarCap(context.money(cap))),
          AmountField(
            controller: borrowAmount,
            quick: {
              for (final q in [100, 250, 500])
                if (q <= cap) q,
              if (cap > 0) cap
            }.toList(),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final a = parseAmount(borrowAmount);
              if (await act(context, ref, GameCommand.takeCamatarLoan(me, a)) &&
                  context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Text(l.borrow(context.money(parseAmount(borrowAmount)))),
          ),
        ],
        if (myLoans.isNotEmpty) FieldLabel(l.loans),
        for (final loan in myLoans)
          _LoanRow(
            loan: loan,
            state: s,
            effectiveRate: eco.loanRate(s, loan.ratePercent),
            canRepay: loan.borrowerId == me,
            onRepay: (amount) =>
                act(context, ref, GameCommand.repayLoan(loan.id, amount)),
          ),
        FieldLabel(l.playerLoan),
        Text(l.lender, style: archivo(13, FontWeight.w600, color: pb.inkMuted)),
        const SizedBox(height: 6),
        PlayerPicker(
            state: s,
            selected: lender,
            exclude: {me},
            onSelected: (id) => setState(() => lender = id)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              flex: 3,
              child: AmountField(
                  controller: p2pAmount, onChanged: () => setState(() {}))),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: TextField(
              controller: p2pRate,
              keyboardType: TextInputType.number,
              style: archivo(26, FontWeight.w800),
              decoration: InputDecoration(labelText: l.ratePerRound),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: lender == null
              ? null
              : () async {
                  final a = parseAmount(p2pAmount);
                  final r = int.tryParse(p2pRate.text) ?? 0;
                  if (await act(
                          context,
                          ref,
                          GameCommand.createPlayerLoan(
                              lenderId: lender!,
                              borrowerId: me,
                              principal: a,
                              ratePercent: r)) &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                },
          child: Text(l.lend(context.money(parseAmount(p2pAmount)))),
        ),
      ],
    );
  }
}

class _LoanRow extends StatelessWidget {
  const _LoanRow({
    required this.loan,
    required this.state,
    required this.effectiveRate,
    required this.canRepay,
    required this.onRepay,
  });

  final Loan loan;
  final GameState state;
  final int effectiveRate;
  final bool canRepay;
  final Future<bool> Function(int) onRepay;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final l = context.l10n;
    final lenderName = loan.lenderId == GameState.bankId
        ? l.camatar
        : state.player(loan.lenderId).name;
    final title = '$lenderName → ${state.player(loan.borrowerId).name}';
    final cash = state.player(loan.borrowerId).cash;
    final half = loan.principal ~/ 2;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
            color: loan.missedPayments > 0 ? pb.storno : pb.rule, width: 1.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: archivo(15.5, FontWeight.w700, color: pb.ink)),
        Text(l.loanOwes(context.money(loan.principal), effectiveRate),
            style: ledgerMono(13,
                color: loan.missedPayments > 0 ? pb.storno : pb.inkMuted)),
        if (canRepay) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (half > 0 && half <= cash)
              OutlinedButton(
                  onPressed: () => onRepay(half),
                  child: Text(l.repayAmount(context.money(half)))),
            FilledButton(
              onPressed:
                  loan.principal <= cash ? () => onRepay(loan.principal) : null,
              child: Text(l.repayAmount(context.money(loan.principal))),
            ),
          ]),
        ],
      ]),
    );
  }
}

/// Ciordeală: pick a mark, see the odds, try your luck.
class CiordealaSheet extends ConsumerStatefulWidget {
  const CiordealaSheet({super.key, required this.thiefId});
  final String thiefId;

  @override
  ConsumerState<CiordealaSheet> createState() => _CiordealaSheetState();
}

class _CiordealaSheetState extends ConsumerState<CiordealaSheet> {
  String? victim;

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final ro = ref.watch(engineProvider).romanian;
    final l = context.l10n;
    final pb = Pb.of(context);
    final ready = ro.thiefReady(s, widget.thiefId);
    final last = s.player(widget.thiefId).ro.lastPickpocketRound;
    final wait =
        last == null ? 0 : RomanianRules.thiefCooldown - (s.round - last);

    return SheetScaffold(
      title: l.ciordeala,
      subtitle: l.ciordealaDesc,
      actions: [
        FilledButton(
          onPressed: !ready || victim == null || ro.victimShielded(s, victim!)
              ? null
              : () async {
                  final v = victim!;
                  final name = s.player(v).name;
                  if (await act(context, ref,
                          GameCommand.pickpocket(widget.thiefId, v)) &&
                      context.mounted) {
                    final last = ref.read(gameProvider)!.state.ledger.last;
                    announce(
                        context,
                        ref,
                        last.type == LedgerType.pickpocketSuccess
                            ? l.stoleOk(context.money(last.amount), name)
                            : l.stoleFail(name, context.money(last.amount)));
                    Navigator.pop(context);
                  }
                },
          child: Text(l.attempt),
        ),
      ],
      children: [
        if (!ready)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Fact(l.cooldown(wait),
                color: pb.storno, icon: Icons.hourglass_bottom),
          ),
        FieldLabel(l.victim),
        for (final p in s.livePlayers.where((p) => p.id != widget.thiefId))
          _VictimRow(
            name: p.name,
            colorIndex: p.colorIndex,
            take: ro.stealAmount(p.cash),
            shielded: ro.victimShielded(s, p.id),
            selected: victim == p.id,
            onTap: () => setState(() => victim = p.id),
          ),
        const SizedBox(height: 6),
        Text(
          '45% · +${context.money(victim == null ? 0 : ro.stealAmount(s.player(victim!).cash))}'
          '   /   55% · −${context.money(ro.failPenalty(s.player(widget.thiefId).cash))}',
          style: ledgerMono(13.5, weight: FontWeight.w600, color: pb.ink),
        ),
      ],
    );
  }
}

class _VictimRow extends StatelessWidget {
  const _VictimRow({
    required this.name,
    required this.colorIndex,
    required this.take,
    required this.shielded,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int colorIndex;
  final int take;
  final bool shielded;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? primary.withValues(alpha: .12) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
              color: selected ? primary : pb.rule, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: shielded ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              TokenDot(colorIndex, active: selected),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(name,
                      style: archivo(16, FontWeight.w700,
                          color: shielded ? pb.inkMuted : pb.ink))),
              Text(shielded ? context.l10n.shielded : '+${context.money(take)}',
                  style: archivo(14, FontWeight.w700,
                      color: shielded ? pb.stamp : pb.credit)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Păcănele: bet slider, a spin, and a loud verdict.
class PacaneleSheet extends ConsumerStatefulWidget {
  const PacaneleSheet({super.key, required this.playerId});
  final String playerId;

  @override
  ConsumerState<PacaneleSheet> createState() => _PacaneleSheetState();
}

class _PacaneleSheetState extends ConsumerState<PacaneleSheet> {
  double bet = 50;
  LedgerEntry? result;

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final ro = ref.watch(engineProvider).romanian;
    final l = context.l10n;
    final pb = Pb.of(context);
    final max = ro.maxBet(s, widget.playerId);
    final block = ro.slotBlock(s, widget.playerId);
    final b = bet.round().clamp(1, max < 1 ? 1 : max);

    final verdict = result == null
        ? null
        : switch (result!.type) {
            LedgerType.slotJackpot => (
                l.slotJackpot(context.money(result!.amount)),
                pb.stamp
              ),
            LedgerType.slotWin => (
                l.slotWin(context.money(result!.amount)),
                pb.credit
              ),
            _ => (l.slotLose(context.money(result!.amount)), pb.storno),
          };

    return SheetScaffold(
      title: l.pacanele,
      subtitle: l.pacaneleDesc,
      actions: [
        if (result != null)
          FilledButton(
              onPressed: () => Navigator.pop(context), child: Text(l.done))
        else
          FilledButton(
            onPressed: block != null || max < 1
                ? null
                : () async {
                    if (await act(context, ref,
                            GameCommand.spin(widget.playerId, b)) &&
                        context.mounted) {
                      setState(() =>
                          result = ref.read(gameProvider)!.state.ledger.last);
                    }
                  },
            child: Text(l.spin(context.money(b))),
          ),
      ],
      children: [
        if (block != null)
          Fact(ruleErrorText(l, block), color: pb.storno, icon: Icons.block)
        else if (verdict != null)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Padding(
              key: ValueKey(result!.seq),
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(verdict.$1,
                  textAlign: TextAlign.center,
                  style: archivo(
                      result!.type == LedgerType.slotJackpot ? 34 : 26,
                      FontWeight.w800,
                      color: verdict.$2,
                      height: 1.15)),
            ),
          )
        else ...[
          FieldLabel('${l.bet} · ${l.maxBet(context.money(max))}'),
          Text(context.money(b),
              style: archivo(44, FontWeight.w800, color: pb.ink)),
          if (max > 1)
            Slider(
              value: b.toDouble(),
              min: 1,
              max: max.toDouble(),
              divisions: max > 1 ? (max - 1).clamp(1, 199) : null,
              onChanged: (v) => setState(() => bet = v),
            ),
        ],
      ],
    );
  }
}
