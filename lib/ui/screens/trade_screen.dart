import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/trade_offer.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../sheets/common.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';

/// Atomic Trade Builder: two sides, each bundling cash, deeds and jail
/// cards; one button swaps everything or nothing.
class TradeScreen extends ConsumerStatefulWidget {
  const TradeScreen({super.key});

  @override
  ConsumerState<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends ConsumerState<TradeScreen> {
  TradeSide? a;
  TradeSide? b;

  void _reset(GameState s) {
    final live = s.livePlayers;
    a = TradeSide(playerId: s.activePlayer.id);
    b = TradeSide(
        playerId: live
            .firstWhere((p) => p.id != a!.playerId, orElse: () => live.first)
            .id);
  }

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final l = context.l10n;
    final pb = Pb.of(context);
    if (a == null ||
        b == null ||
        s.tryPlayer(a!.playerId)?.bankrupt != false ||
        s.tryPlayer(b!.playerId)?.bankrupt != false) {
      _reset(s);
    }
    final offer = TradeOffer(a: a!, b: b!);

    final sides = [
      _SidePanel(
        side: a!,
        state: s,
        exclude: b!.playerId,
        onChanged: (v) => setState(() => a = v),
      ),
      _SidePanel(
        side: b!,
        state: s,
        exclude: a!.playerId,
        onChanged: (v) => setState(() => b = v),
      ),
    ];

    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 720;
      return Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              if (wide)
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: sides[0]),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 60, 12, 0),
                    child: Icon(Icons.swap_horiz, size: 32, color: pb.inkMuted),
                  ),
                  Expanded(child: sides[1]),
                ])
              else ...[
                sides[0],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Icon(Icons.swap_vert, size: 30, color: pb.inkMuted),
                ),
                sides[1],
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            decoration:
                BoxDecoration(border: Border(top: BorderSide(color: pb.rule))),
            child: Row(children: [
              Expanded(
                child: Text(offer.isEmpty ? l.tradeEmpty : '',
                    style: archivo(14, FontWeight.w500, color: pb.inkMuted)),
              ),
              FilledButton.icon(
                onPressed: offer.isEmpty
                    ? null
                    : () async {
                        if (await act(context, ref, GameCommand.trade(offer)) &&
                            context.mounted) {
                          announce(context, ref, l.tradeDone);
                          setState(() => _reset(ref.read(gameProvider)!.state));
                        }
                      },
                icon: const Icon(Icons.swap_horiz),
                label: Text(l.tradeExecute),
              ),
            ]),
          ),
        ),
      ]);
    });
  }
}

class _SidePanel extends ConsumerStatefulWidget {
  const _SidePanel({
    required this.side,
    required this.state,
    required this.exclude,
    required this.onChanged,
  });

  final TradeSide side;
  final GameState state;
  final String exclude;
  final ValueChanged<TradeSide> onChanged;

  @override
  ConsumerState<_SidePanel> createState() => _SidePanelState();
}

class _SidePanelState extends ConsumerState<_SidePanel> {
  late final cash = TextEditingController(
      text: widget.side.cash == 0 ? '' : '${widget.side.cash}');

  @override
  void didUpdateWidget(covariant _SidePanel old) {
    super.didUpdateWidget(old);
    if (widget.side.cash == 0 &&
        cash.text.isNotEmpty &&
        old.side.playerId != widget.side.playerId) {
      cash.clear();
    }
    if (widget.side.isEmpty &&
        old.side != widget.side &&
        cash.text.isNotEmpty &&
        widget.side.cash == 0) {
      cash.clear();
    }
  }

  @override
  void dispose() {
    cash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final side = widget.side;
    final board = ref.watch(boardProvider);
    final l = context.l10n;
    final pb = Pb.of(context);
    final player = s.player(side.playerId);
    final deeds = board.properties
        .where((p) => s.deeds[p.id]?.ownerId == side.playerId)
        .toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FieldLabel(l.tradeGives(player.name)),
      PlayerPicker(
        state: s,
        selected: side.playerId,
        exclude: {widget.exclude},
        onSelected: (id) {
          cash.clear();
          widget.onChanged(TradeSide(playerId: id));
        },
      ),
      const SizedBox(height: 12),
      TextField(
        controller: cash,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: archivo(22, FontWeight.w800),
        decoration: InputDecoration(
          labelText: l.cash,
          helperText: '${l.cash} ${context.money(player.cash)}',
        ),
        onChanged: (v) =>
            widget.onChanged(side.copyWith(cash: int.tryParse(v) ?? 0)),
      ),
      if (player.jailCards > 0) ...[
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: Text(l.jailCards,
                  style: archivo(15, FontWeight.w600, color: pb.ink))),
          IconButton(
            onPressed: side.jailCards > 0
                ? () => widget
                    .onChanged(side.copyWith(jailCards: side.jailCards - 1))
                : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${side.jailCards}',
              style: archivo(18, FontWeight.w800, color: pb.ink)),
          IconButton(
            onPressed: side.jailCards < player.jailCards
                ? () => widget
                    .onChanged(side.copyWith(jailCards: side.jailCards + 1))
                : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ]),
      ],
      const SizedBox(height: 8),
      for (final p in deeds)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: side.propertyIds.contains(p.id),
          onChanged: (v) {
            final ids = [...side.propertyIds];
            v == true ? ids.add(p.id) : ids.remove(p.id);
            widget.onChanged(side.copyWith(propertyIds: ids));
          },
          title: Row(children: [
            GroupSwatch(groupColor(p.group)),
            const SizedBox(width: 8),
            Expanded(
                child: Text(p.name,
                    style: archivo(15, FontWeight.w600, color: pb.ink))),
          ]),
          subtitle: s.deeds[p.id]!.mortgaged
              ? Text(l.mortgaged,
                  style: archivo(12.5, FontWeight.w600, color: pb.storno))
              : null,
        ),
    ]);
  }
}
