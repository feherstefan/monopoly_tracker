import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/board.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'buy_sheet.dart';
import 'common.dart';

/// A title deed: its rent table and every action its owner can take.
class DeedSheet extends ConsumerWidget {
  const DeedSheet({super.key, required this.propertyId});
  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = watchGame(ref);
    final engine = ref.watch(engineProvider);
    final eco = engine.economy;
    final l = context.l10n;
    final pb = Pb.of(context);
    final def = ref.watch(boardProvider)[propertyId];
    final deed = s.deeds[propertyId];
    final owner = deed == null ? null : s.player(deed.ownerId);
    final ownerId = deed?.ownerId;

    void run(GameStateFn f) => act(context, ref, f);

    final rentLabels = <(String, int)>[
      if (def.isStreet) ...[
        (l.rentBase, def.rentTable[0]),
        for (var h = 1; h <= 4; h++) (l.rentHouses(h), def.rentTable[h]),
        (l.rentHotel, def.rentTable[5]),
      ] else if (def.kind == PropertyKind.railroad) ...[
        for (var n = 1; n <= 4; n++) (l.prRailroads(n), 25 * (1 << (n - 1))),
      ],
    ];

    final List<Widget> actions = [];
    if (deed == null) {
      actions.add(FilledButton(
        onPressed: () {
          Navigator.pop(context);
          showPaperSheet(
              context, (_) => BuySheet(initialPropertyId: propertyId));
        },
        child: Text(l.buyFor(context.money(eco.purchasePrice(s, propertyId)))),
      ));
    } else {
      if (def.isStreet && !deed.mortgaged) {
        final canBuild =
            _ok(() => engine.checkCanBuild(s, ownerId!, propertyId));
        actions.add(FilledButton(
          onPressed: canBuild
              ? () => run((e, st) => e.build(st, ownerId!, propertyId))
              : null,
          child: Text(l.deedBuild(context.money(def.houseCost))),
        ));
        if (s.isRomanian) {
          final q = engine.romanian.faraFacturaQuote(propertyId);
          actions.add(OutlinedButton(
            style: OutlinedButton.styleFrom(
                foregroundColor: pb.stamp,
                side: BorderSide(color: pb.stamp, width: 1.5)),
            onPressed: canBuild
                ? () => run((e, st) =>
                    e.romanian.buildFaraFactura(st, ownerId!, propertyId))
                : null,
            child: Text(l.deedFaraFactura(context.money(q.cost))),
          ));
        }
        if (deed.houses > 0) {
          actions.add(OutlinedButton(
            onPressed: () =>
                run((e, st) => e.sellBuilding(st, ownerId!, propertyId)),
            child: Text(l.deedSell(context.money(def.houseCost ~/ 2))),
          ));
        }
      }
      actions.add(deed.mortgaged
          ? OutlinedButton(
              onPressed: () =>
                  run((e, st) => e.unmortgage(st, ownerId!, propertyId)),
              child: Text(
                  l.deedUnmortgage(context.money(eco.unmortgageCost(def)))),
            )
          : OutlinedButton(
              onPressed: () =>
                  run((e, st) => e.mortgage(st, ownerId!, propertyId)),
              child: Text(l.deedMortgage(context.money(def.mortgageValue))),
            ));
    }

    final current = deed == null ? null : eco.rent(s, propertyId, dice: 7);

    return SheetScaffold(
      title: def.name,
      actions: actions,
      children: [
        Row(children: [
          GroupSwatch(groupColor(def.group), size: 18),
          const SizedBox(width: 8),
          Text(groupName(l, def.group),
              style: archivo(14, FontWeight.w600, color: pb.inkMuted)),
          const Spacer(),
          if (owner != null) ...[
            TokenDot(owner.colorIndex, active: true),
            const SizedBox(width: 6),
            Text(owner.name,
                style: archivo(15, FontWeight.w700, color: pb.ink)),
          ] else
            Text(l.unowned,
                style: archivo(15, FontWeight.w700, color: pb.inkMuted)),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (deed?.mortgaged ?? false) Fact(l.mortgaged, color: pb.storno),
          if (deed != null &&
              def.kind != PropertyKind.utility &&
              current != null)
            Fact(l.rentNow(context.money(current.amount))),
          if (deed?.rentBlockedThroughRound != null &&
              s.round <= deed!.rentBlockedThroughRound!)
            Fact(l.rentBlocked(deed.rentBlockedThroughRound!), color: pb.stamp),
          if (def.isStreet && (deed?.houses ?? 0) > 0)
            Fact(deed!.hasHotel ? l.rentHotel : l.rentHouses(deed.houses),
                icon: Icons.home_outlined),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: pb.paperDeep,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: pb.rule),
          ),
          child: Column(children: [
            if (def.kind == PropertyKind.utility)
              for (final line in [l.utilOne, l.utilBoth])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child:
                          Text(line, style: ledgerMono(13.5, color: pb.ink))),
                ),
            for (final (label, value) in rentLabels)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(
                      child:
                          Text(label, style: ledgerMono(13.5, color: pb.ink))),
                  Text(context.money(value),
                      style: ledgerMono(13.5,
                          weight: FontWeight.w600, color: pb.ink)),
                ]),
              ),
            const Divider(height: 18),
            Row(children: [
              Expanded(
                  child: Text(l.mortgageValue(context.money(def.mortgageValue)),
                      style: ledgerMono(12.5, color: pb.inkMuted))),
              if (def.isStreet)
                Text(l.houseCost(context.money(def.houseCost)),
                    style: ledgerMono(12.5, color: pb.inkMuted)),
            ]),
          ]),
        ),
        if (s.isRomanian && def.isStreet && deed != null && !deed.mortgaged)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(l.faraFacturaHint,
                style: archivo(13.5, FontWeight.w500, color: pb.stamp)),
          ),
      ],
    );
  }

  static bool _ok(void Function() check) {
    try {
      check();
      return true;
    } catch (_) {
      return false;
    }
  }
}
