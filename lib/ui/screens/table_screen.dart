import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/player.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../sheets/buy_sheet.dart';
import '../sheets/common.dart';
import '../sheets/player_sheet.dart';
import '../sheets/rent_sheet.dart';
import '../sheets/romanian_sheets.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import '../widgets/passbook_line.dart';
import 'passbook_screen.dart';

/// The banker's home: whose turn, their cash at table-reading size, the
/// four common moves, everyone else at equal scale, and the latest lines.
class TableScreen extends ConsumerWidget {
  const TableScreen(
      {super.key, required this.onOpenTrade, required this.onOpenPassbook});

  final VoidCallback onOpenTrade;
  final VoidCallback onOpenPassbook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = watchGame(ref);
    return LayoutBuilder(builder: (context, c) {
      // Two panes from tablet width: the table column stays phone-sized
      // and the passbook takes the rest.
      final wide = c.maxWidth >= 680;
      final table = ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _ActiveBlock(state: s),
          _Actions(state: s, onOpenTrade: onOpenTrade),
          _Others(state: s),
          if (!wide) _Recent(state: s, onOpenPassbook: onOpenPassbook),
        ],
      );
      if (!wide) return table;
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: (c.maxWidth * .55).clamp(380.0, 600.0), child: table),
        VerticalDivider(width: 1, color: Pb.of(context).rule),
        const Expanded(child: PassbookScreen(embedded: true)),
      ]);
    });
  }
}

class _ActiveBlock extends ConsumerWidget {
  const _ActiveBlock({required this.state});
  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pb = Pb.of(context);
    final l = context.l10n;
    final eco = ref.watch(engineProvider).economy;
    final p = state.activePlayer;
    final camatar = state.camatarLoanOf(p.id);
    final macro = state.activeMacro();
    final secrets = ref.watch(netProvider).showsSecretsOf(p.id);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(
                color: Theme.of(context).colorScheme.primary, width: 2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (macro != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Fact(l.macroActive(macroName(l, macro.type), macro.endRound),
                color: pb.storno, icon: Icons.trending_up),
          ),
        InkWell(
          onTap: () =>
              showPaperSheet(context, (_) => PlayerSheet(playerId: p.id)),
          borderRadius: BorderRadius.circular(8),
          child: Row(children: [
            TokenDot(p.colorIndex, active: true, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l.turnOf(p.name),
                  style: archivo(21, FontWeight.w800, color: pb.ink),
                  overflow: TextOverflow.ellipsis),
            ),
            Text('${l.netWorth} ', style: caps(pb.inkMuted)),
            Text(context.money(eco.netWorth(state, p.id)),
                style: archivo(15, FontWeight.w700, color: pb.ink)),
          ]),
        ),
        const SizedBox(height: 10),
        Text(l.cash.toUpperCase(), style: caps(pb.inkMuted)),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(context.money(p.cash),
              style: archivo(60, FontWeight.w800,
                  color: p.inDebt ? pb.storno : pb.ink,
                  height: 1.0,
                  spacing: -1.5)),
        ),
        if (p.inDebt)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l.inDebtHint,
                style: archivo(14, FontWeight.w600, color: pb.storno)),
          ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          Fact(l.deedsCount(state.deedsOf(p.id).length)),
          if (p.inJail) Fact(l.inJail, color: pb.storno, icon: Icons.lock),
          if (p.jailCards > 0) Fact(l.jailCardsCount(p.jailCards)),
          if (state.isRomanian) ...[
            // On a shared table each phone keeps its own ANAF secrets.
            if (secrets) ...[
              Fact(l.auditRisk(p.ro.auditRisk), color: pb.stamp),
              if (p.ro.evadedTotal > 0)
                Fact(l.evadedAmount(context.money(p.ro.evadedTotal)),
                    color: pb.stamp),
            ],
            if (camatar != null)
              Fact(
                  l.loanOwes(context.money(camatar.principal),
                      eco.loanRate(state, camatar.ratePercent)),
                  color: pb.storno),
          ],
          if (state.settings.houseRules.freeParkingPot && state.pot > 0)
            Fact(l.pot(context.money(state.pot)), icon: Icons.savings_outlined),
        ]),
      ]),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.state, required this.onOpenTrade});
  final GameState state;
  final VoidCallback onOpenTrade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final p = state.activePlayer;
    final next = _nextPlayer(state);
    final ro = ref.watch(engineProvider).romanian;

    Widget big(String label, IconData icon, VoidCallback onTap,
        {bool filled = true}) {
      final child = Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 22),
        const SizedBox(height: 4),
        Text(label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: archivo(13, FontWeight.w700)),
      ]);
      final style = ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 72)),
        padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 4, vertical: 10)),
      );
      return Expanded(
        child: filled
            ? FilledButton(onPressed: onTap, style: style, child: child)
            : OutlinedButton(onPressed: onTap, style: style, child: child),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          big(l.actionRent, Icons.payments_outlined,
              () => showPaperSheet(context, (_) => const RentSheet())),
          const SizedBox(width: 8),
          big(l.actionGo, Icons.flag_outlined, () async {
            final pay = ref.read(engineProvider).economy.goPayout(state);
            if (await act(context, ref, GameCommand.collectGo(p.id)) &&
                context.mounted) {
              announce(
                  context, ref, '${l.lgGo(p.name)} · +${context.money(pay)}');
            }
          }),
          const SizedBox(width: 8),
          big(l.actionBuy, Icons.add_home_outlined,
              () => showPaperSheet(context, (_) => const BuySheet()),
              filled: false),
          const SizedBox(width: 8),
          big(l.actionTrade, Icons.swap_horiz, onOpenTrade, filled: false),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          OutlinedButton.icon(
            onPressed: () =>
                showPaperSheet(context, (_) => PlayerSheet(playerId: p.id)),
            icon: const Icon(Icons.more_horiz),
            label: Text(l.actionMore),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: pb.ink,
                foregroundColor: pb.paper,
              ),
              onPressed: () => act(context, ref, GameCommand.endTurn()),
              icon: const Icon(Icons.arrow_forward),
              label:
                  Text(l.endTurnTo(next.name), overflow: TextOverflow.ellipsis),
            ),
          ),
        ]),
        if (state.isRomanian) ...[
          const SizedBox(height: 18),
          SectionRule(l.roSection),
          const SizedBox(height: 10),
          Row(children: [
            _RoButton(
              label: l.camatar,
              icon: Icons.handshake_outlined,
              onTap: () =>
                  showPaperSheet(context, (_) => LoansSheet(playerId: p.id)),
            ),
            const SizedBox(width: 8),
            _RoButton(
              label: l.ciordeala,
              icon: Icons.back_hand_outlined,
              onTap: ro.thiefReady(state, p.id)
                  ? () => showPaperSheet(
                      context, (_) => CiordealaSheet(thiefId: p.id))
                  : null,
            ),
            const SizedBox(width: 8),
            _RoButton(
              label: l.pacanele,
              icon: Icons.casino_outlined,
              blockedReason: ro.slotBlock(state, p.id) == null
                  ? null
                  : ruleErrorText(l, ro.slotBlock(state, p.id)!),
              onTap: ro.slotBlock(state, p.id) == null
                  ? () => showPaperSheet(
                      context, (_) => PacaneleSheet(playerId: p.id))
                  : null,
            ),
          ]),
        ],
      ]),
    );
  }

  static Player _nextPlayer(GameState s) {
    var i = s.activeIndex;
    do {
      i = (i + 1) % s.players.length;
    } while (s.players[i].bankrupt && i != s.activeIndex);
    return s.players[i];
  }
}

class _RoButton extends StatelessWidget {
  const _RoButton(
      {required this.label,
      required this.icon,
      this.onTap,
      this.blockedReason});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final String? blockedReason;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final button = OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: pb.stamp,
        side: BorderSide(color: onTap == null ? pb.rule : pb.stamp, width: 1.5),
        minimumSize: const Size(0, 64),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      ),
      onPressed: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 21),
        const SizedBox(height: 3),
        Text(label, style: archivo(13, FontWeight.w700)),
      ]),
    );
    return Expanded(
      child: blockedReason == null
          ? button
          : Tooltip(message: blockedReason!, child: button),
    );
  }
}

class _Others extends ConsumerWidget {
  const _Others({required this.state});
  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pb = Pb.of(context);
    final l = context.l10n;
    final eco = ref.watch(engineProvider).economy;
    final others = [
      for (var i = 1; i < state.players.length; i++)
        state.players[(state.activeIndex + i) % state.players.length]
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(children: [
        Container(
          height: 30,
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      color: Theme.of(context).colorScheme.primary, width: 2))),
          child: Row(children: [
            Expanded(
                child: Text(l.player.toUpperCase(), style: caps(pb.inkMuted))),
            SizedBox(
                width: 92,
                child: Text(l.cash.toUpperCase(),
                    textAlign: TextAlign.right, style: caps(pb.inkMuted))),
            SizedBox(
                width: 92,
                child: Text(l.worth.toUpperCase(),
                    textAlign: TextAlign.right, style: caps(pb.inkMuted))),
          ]),
        ),
        for (final p in others)
          InkWell(
            onTap: () =>
                showPaperSheet(context, (_) => PlayerSheet(playerId: p.id)),
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: pb.rule))),
              child: Row(children: [
                TokenDot(p.colorIndex),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(p.name,
                            style: archivo(16, FontWeight.w600,
                                    color: p.bankrupt ? pb.inkMuted : pb.ink)
                                .copyWith(
                                    decoration: p.bankrupt
                                        ? TextDecoration.lineThrough
                                        : null)),
                        if (p.bankrupt ||
                            p.inJail ||
                            (state.isRomanian &&
                                state.camatarLoanOf(p.id) != null))
                          Text(
                            [
                              if (p.bankrupt) l.bankrupt,
                              if (p.inJail) l.inJail,
                              if (state.isRomanian &&
                                  state.camatarLoanOf(p.id) != null)
                                l.camatar,
                            ].join(' · '),
                            style: archivo(12.5, FontWeight.w600,
                                color: pb.storno),
                          ),
                      ]),
                ),
                SizedBox(
                  width: 92,
                  child: Text(context.money(p.cash),
                      textAlign: TextAlign.right,
                      style: archivo(16, FontWeight.w700,
                          color: p.inDebt ? pb.storno : pb.ink)),
                ),
                SizedBox(
                  width: 92,
                  child: Text(
                      p.bankrupt
                          ? '—'
                          : context.money(eco.netWorth(state, p.id)),
                      textAlign: TextAlign.right,
                      style: archivo(16, FontWeight.w500, color: pb.inkMuted)),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _Recent extends ConsumerWidget {
  const _Recent({required this.state, required this.onOpenPassbook});
  final GameState state;
  final VoidCallback onOpenPassbook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameProvider)!;
    final board = ref.watch(boardProvider);
    final l = context.l10n;
    final lines = state.ledger.reversed.take(3).toList();
    final newest = state.ledger.isEmpty ? -1 : state.ledger.last.seq;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionRule(l.recentLines,
            trailing:
                TextButton(onPressed: onOpenPassbook, child: Text(l.seeAll))),
        for (final e in session.struck.take(1))
          PassbookLine(
              key: ValueKey('x${e.seq}'),
              entry: e,
              state: state,
              board: board,
              struck: true),
        for (final e in lines)
          PassbookLine(
            key: ValueKey(e.seq),
            entry: e,
            state: state,
            board: board,
            fresh: e.seq == newest && session.latestUndoable,
          ),
      ]),
    );
  }
}
