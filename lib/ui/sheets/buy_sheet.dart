import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'common.dart';

/// Buy an unowned deed for the active player, or send it to auction.
class BuySheet extends ConsumerStatefulWidget {
  const BuySheet({super.key, this.initialPropertyId});
  final String? initialPropertyId;

  @override
  ConsumerState<BuySheet> createState() => _BuySheetState();
}

class _BuySheetState extends ConsumerState<BuySheet> {
  late String? propertyId = widget.initialPropertyId;
  String? buyer;

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final board = ref.watch(boardProvider);
    final eco = ref.watch(engineProvider).economy;
    final l = context.l10n;
    final pb = Pb.of(context);
    buyer ??= s.activePlayer.id;

    final unowned =
        board.properties.where((p) => !s.deeds.containsKey(p.id)).toList();
    final selected = propertyId == null ? null : board[propertyId!];
    final price = selected == null ? 0 : eco.purchasePrice(s, selected.id);

    return SheetScaffold(
      title: l.buyTitle,
      actions: [
        FilledButton(
          onPressed: selected == null
              ? null
              : () async {
                  if (await act(context, ref,
                          GameCommand.buyProperty(buyer!, selected.id)) &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                },
          child: Text(
              selected == null ? l.pickDeed : l.buyFor(context.money(price))),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.gavel),
          onPressed: selected == null
              ? null
              : () {
                  final id = selected.id;
                  Navigator.pop(context);
                  showPaperSheet(context, (_) => AuctionSheet(propertyId: id));
                },
          label: Text(l.auction),
        ),
      ],
      children: [
        FieldLabel(l.player),
        PlayerPicker(
            state: s,
            selected: buyer,
            onSelected: (id) => setState(() => buyer = id)),
        FieldLabel(l.property),
        if (unowned.isEmpty)
          Text(l.allSold,
              style: archivo(15, FontWeight.w400, color: pb.inkMuted)),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in unowned)
            ChoiceChip(
              avatar: GroupSwatch(groupColor(p.group), size: 12),
              label: Text(
                  '${p.name} · ${context.money(eco.purchasePrice(s, p.id))}'),
              selected: p.id == propertyId,
              showCheckmark: false,
              onSelected: (_) => setState(() => propertyId = p.id),
            ),
        ]),
      ],
    );
  }
}

/// Quick Auction: bid buttons per player, a 10-second clock that resets on
/// every bid, and a one-tap sale to the high bidder.
class AuctionSheet extends ConsumerStatefulWidget {
  const AuctionSheet({super.key, required this.propertyId});
  final String propertyId;

  @override
  ConsumerState<AuctionSheet> createState() => _AuctionSheetState();
}

class _AuctionSheetState extends ConsumerState<AuctionSheet> {
  static const clock = 10;
  int high = 0;
  String? leader;
  int step = 10;
  int left = clock;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void bid(String playerId) {
    setState(() {
      high += step;
      leader = playerId;
      left = clock;
    });
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!context.mounted) return;
      setState(() => left = (left - 1).clamp(0, clock));
      if (left == 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final board = ref.watch(boardProvider);
    final l = context.l10n;
    final pb = Pb.of(context);
    final def = board[widget.propertyId];
    final leaderName = leader == null ? null : s.player(leader!).name;

    return SheetScaffold(
      title: l.auctionTitle(def.name),
      actions: [
        FilledButton(
          onPressed: leader == null
              ? null
              : () async {
                  final who = leader!, price = high;
                  if (await act(
                          context,
                          ref,
                          GameCommand.auctionSale(
                              who, widget.propertyId, price)) &&
                      context.mounted) {
                    Navigator.pop(context);
                  }
                },
          child: Text(leader == null
              ? l.noBids
              : l.sellTo(leaderName!, context.money(high))),
        ),
      ],
      children: [
        Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.highBid.toUpperCase(), style: caps(pb.inkMuted)),
              Text(context.money(high),
                  style: archivo(48, FontWeight.w800,
                      color: pb.ink, height: 1.05)),
              Text(leaderName ?? l.noBids,
                  style: archivo(15, FontWeight.w600, color: pb.inkMuted)),
            ]),
          ),
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(
                value: leader == null ? 0 : left / clock,
                strokeWidth: 6,
                color: left <= 3
                    ? pb.storno
                    : Theme.of(context).colorScheme.primary,
                backgroundColor: pb.rule,
              ),
              Text(l.timeLeft(left),
                  style: archivo(18, FontWeight.w800, color: pb.ink)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        SegmentedButton<int>(
          segments: [
            for (final v in [1, 10, 50, 100])
              ButtonSegment(value: v, label: Text('+$v')),
          ],
          selected: {step},
          onSelectionChanged: (v) => setState(() => step = v.first),
        ),
        const SizedBox(height: 14),
        for (final p in s.livePlayers)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              onPressed: p.cash >= high + step ? () => bid(p.id) : null,
              child: Row(children: [
                TokenDot(p.colorIndex, active: p.id == leader),
                const SizedBox(width: 10),
                Expanded(child: Text(p.name)),
                Text(
                    '${context.money(high + step)}  ·  ${context.money(p.cash)}',
                    style: archivo(13, FontWeight.w600)),
              ]),
            ),
          ),
      ],
    );
  }
}
