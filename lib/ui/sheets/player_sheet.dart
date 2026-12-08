import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../domain/models/game_state.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import 'common.dart';

/// Every other money move for one player: taxes, bank payouts, paying
/// another player, the pot, jail, bankruptcy.
class PlayerSheet extends ConsumerWidget {
  const PlayerSheet({super.key, required this.playerId});
  final String playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = watchGame(ref);
    final eco = ref.watch(engineProvider).economy;
    final l = context.l10n;
    final pb = Pb.of(context);
    final p = s.player(playerId);
    final rules = s.settings.houseRules;

    void open(Widget sheet) {
      Navigator.pop(context);
      showPaperSheet(context, (_) => sheet);
    }

    Future<void> quick(GameCommand command) async {
      if (await act(context, ref, command) && context.mounted) {
        Navigator.pop(context);
      }
    }

    Widget tile(IconData icon, String label, VoidCallback? onTap,
            {Color? color}) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          minTileHeight: 52,
          leading: Icon(icon,
              color: onTap == null ? pb.inkMuted : (color ?? pb.ink)),
          title: Text(label,
              style: archivo(16, FontWeight.w600,
                  color: onTap == null ? pb.inkMuted : (color ?? pb.ink))),
          onTap: onTap,
        );

    return SheetScaffold(
      title: p.name,
      subtitle:
          '${l.cash} ${context.money(p.cash)} · ${l.netWorth} ${context.money(eco.netWorth(s, p.id))}',
      children: [
        tile(Icons.receipt_long, l.payTax,
            () => open(_TaxSheet(playerId: playerId))),
        tile(Icons.south_west, l.receiveBank,
            () => open(_MoneySheet(playerId: playerId, fromBank: true))),
        tile(Icons.swap_horiz, l.payPlayer,
            () => open(_MoneySheet(playerId: playerId, fromBank: false))),
        if (rules.doubleGoOnExact)
          tile(Icons.flag, l.goExact,
              () => quick(GameCommand.collectGo(playerId, exact: true))),
        if (rules.freeParkingPot && s.pot > 0)
          tile(Icons.savings, l.claimPot(context.money(s.pot)),
              () => quick(GameCommand.claimPot(playerId))),
        const Divider(),
        if (!p.inJail)
          tile(Icons.lock, l.sendJail,
              () => quick(GameCommand.sendToJail(playerId)))
        else ...[
          tile(Icons.lock_open, l.leaveJailPay(context.money(eco.fee(s, 50))),
              () => quick(GameCommand.leaveJail(playerId))),
          tile(
              Icons.style,
              l.useJailCard,
              p.jailCards > 0
                  ? () => quick(GameCommand.leaveJail(playerId, useCard: true))
                  : null),
        ],
        tile(Icons.style_outlined, l.gainJailCard,
            () => quick(GameCommand.gainJailCard(playerId))),
        const Divider(),
        tile(Icons.money_off, l.declareBankruptcy,
            () => open(_BankruptcySheet(playerId: playerId)),
            color: pb.storno),
      ],
    );
  }
}

class _TaxSheet extends ConsumerStatefulWidget {
  const _TaxSheet({required this.playerId});
  final String playerId;

  @override
  ConsumerState<_TaxSheet> createState() => _TaxSheetState();
}

class _TaxSheetState extends ConsumerState<_TaxSheet> {
  final amount = TextEditingController();

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> pay(int base) async {
    if (await act(context, ref, GameCommand.payTax(widget.playerId, base)) &&
        mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final eco = ref.watch(engineProvider).economy;
    final l = context.l10n;
    return SheetScaffold(
      title: l.payTax,
      subtitle: s.player(widget.playerId).name,
      actions: [
        FilledButton(
          onPressed: () => pay(parseAmount(amount)),
          child:
              Text(l.payAmount(context.money(eco.fee(s, parseAmount(amount))))),
        ),
      ],
      children: [
        OutlinedButton(
            onPressed: () => pay(200),
            child: Text('${l.incomeTax} · ${context.money(eco.fee(s, 200))}')),
        const SizedBox(height: 10),
        OutlinedButton(
            onPressed: () => pay(100),
            child: Text('${l.luxuryTax} · ${context.money(eco.fee(s, 100))}')),
        FieldLabel(l.otherAmount),
        AmountField(
            controller: amount,
            quick: const [15, 50, 100, 150],
            onChanged: () => setState(() {})),
      ],
    );
  }
}

class _MoneySheet extends ConsumerStatefulWidget {
  const _MoneySheet({required this.playerId, required this.fromBank});
  final String playerId;
  final bool fromBank;

  @override
  ConsumerState<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends ConsumerState<_MoneySheet> {
  final amount = TextEditingController();
  String? other;

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final l = context.l10n;
    final me = widget.playerId;
    return SheetScaffold(
      title: widget.fromBank ? l.receiveBank : l.payPlayer,
      subtitle: s.player(me).name,
      actions: [
        FilledButton(
          onPressed: () async {
            final a = parseAmount(amount);
            final to = other;
            final ok = widget.fromBank
                ? await act(
                    context, ref, GameCommand.transfer(GameState.bankId, me, a))
                : to != null &&
                    await act(context, ref, GameCommand.transfer(me, to, a));
            if (ok && context.mounted) Navigator.pop(context);
          },
          child: Text(l.apply),
        ),
      ],
      children: [
        if (!widget.fromBank) ...[
          FieldLabel(l.to),
          PlayerPicker(
            state: s,
            selected: other,
            exclude: {me},
            includeBank: true,
            onSelected: (id) => setState(() => other = id),
          ),
        ],
        FieldLabel(l.amount),
        AmountField(
            controller: amount,
            autofocus: widget.fromBank,
            quick: const [10, 25, 50, 100, 200]),
      ],
    );
  }
}

class _BankruptcySheet extends ConsumerStatefulWidget {
  const _BankruptcySheet({required this.playerId});
  final String playerId;

  @override
  ConsumerState<_BankruptcySheet> createState() => _BankruptcySheetState();
}

class _BankruptcySheetState extends ConsumerState<_BankruptcySheet> {
  String creditor = GameState.bankId;

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final l = context.l10n;
    final pb = Pb.of(context);
    final name = s.player(widget.playerId).name;
    return SheetScaffold(
      title: l.declareBankruptcy,
      subtitle: l.bankruptConfirm(name),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: pb.storno, foregroundColor: Colors.white),
          onPressed: () async {
            final to = creditor == GameState.bankId ? null : creditor;
            if (await act(
                    context,
                    ref,
                    GameCommand.declareBankruptcy(widget.playerId,
                        creditorId: to)) &&
                context.mounted) {
              Navigator.pop(context);
            }
          },
          child: Text(l.declareBankruptcy),
        ),
      ],
      children: [
        FieldLabel(l.bankruptTo),
        PlayerPicker(
          state: s,
          selected: creditor,
          exclude: {widget.playerId},
          includeBank: true,
          onSelected: (id) => setState(() => creditor = id),
        ),
      ],
    );
  }
}
