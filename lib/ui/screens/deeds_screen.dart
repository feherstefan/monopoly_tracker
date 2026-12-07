import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/board.dart';
import '../../domain/models/game_state.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../sheets/common.dart';
import '../sheets/deed_sheet.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';

/// Every deed on the board by colour group, filterable by owner.
class DeedsScreen extends ConsumerStatefulWidget {
  const DeedsScreen({super.key});

  @override
  ConsumerState<DeedsScreen> createState() => _DeedsScreenState();
}

class _DeedsScreenState extends ConsumerState<DeedsScreen> {
  /// null = all, bankId = unowned, otherwise a player id.
  String? filter;

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final board = ref.watch(boardProvider);
    final eco = ref.watch(engineProvider).economy;
    final l = context.l10n;

    bool show(PropertyDef p) {
      final owner = s.deeds[p.id]?.ownerId;
      if (filter == null) return true;
      if (filter == GameState.bankId) return owner == null;
      return owner == filter;
    }

    // Colour sets first, in board order, then railroads and utilities.
    final groups = <ColorGroup, List<PropertyDef>>{
      for (final g in ColorGroup.values)
        if (board.inGroup(g).where(show).isNotEmpty)
          g: board.inGroup(g).where(show).toList(),
    };

    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 1100
          ? 3
          : c.maxWidth >= 700
              ? 2
              : 1;
      const pad = EdgeInsets.symmetric(horizontal: 20);
      final sections = [
        for (final entry in groups.entries)
          _GroupSection(
            group: entry.key,
            children: [
              for (final p in entry.value)
                _DeedRow(
                    def: p, state: s, rent: eco.rent(s, p.id, dice: 7).amount),
            ],
          ),
      ];
      return ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: [
          // Padding inside the scroller, so chips run to the screen edge.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: pad,
            child: Row(children: [
              for (final (id, label) in [
                (null, l.filterAll),
                for (final p in s.livePlayers) (p.id, p.name),
                (GameState.bankId, l.filterBank),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: filter == id,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => filter = id),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: pad,
            child: cols == 1
                ? Column(children: sections)
                : Wrap(
                    spacing: 24,
                    children: [
                      for (final sec in sections)
                        SizedBox(
                            width: (c.maxWidth - 40 - 24 * (cols - 1)) / cols,
                            child: sec),
                    ],
                  ),
          ),
        ],
      );
    });
  }
}

/// A colour group as a title-deed band with its deeds ruled beneath.
class _GroupSection extends StatelessWidget {
  const _GroupSection({required this.group, required this.children});
  final ColorGroup group;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final color = groupColor(group);
    final onColor = _contrast(color, Colors.white) >= 4.5
        ? Colors.white
        : const Color(0xFF1A2420);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Text(groupName(context.l10n, group).toUpperCase(),
              style: caps(onColor)),
        ),
        ...children,
      ]),
    );
  }
}

class _DeedRow extends StatelessWidget {
  const _DeedRow({required this.def, required this.state, required this.rent});
  final PropertyDef def;
  final GameState state;
  final int rent;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final l = context.l10n;
    final deed = state.deeds[def.id];
    final owner = deed == null ? null : state.player(deed.ownerId);
    final mortgaged = deed?.mortgaged ?? false;
    final blocked = deed?.rentBlockedThroughRound != null &&
        state.round <= deed!.rentBlockedThroughRound!;

    final status = <String>[
      if (mortgaged) l.mortgaged,
      if (deed != null && deed.houses > 0)
        deed.hasHotel ? l.rentHotel : l.rentHouses(deed.houses),
      if (blocked) l.stampDosar,
    ];

    return Material(
      color: mortgaged ? pb.paperDeep : Colors.transparent,
      child: InkWell(
        onTap: () =>
            showPaperSheet(context, (_) => DeedSheet(propertyId: def.id)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration:
              BoxDecoration(border: Border(bottom: BorderSide(color: pb.rule))),
          child: Row(children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(def.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: archivo(15.5,
                          owner == null ? FontWeight.w500 : FontWeight.w700,
                          color: owner == null ? pb.inkMuted : pb.ink)),
                  if (owner != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(children: [
                        TokenDot(owner.colorIndex, size: 9, active: true),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            [owner.name, ...status].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: archivo(13, FontWeight.w500,
                                color: mortgaged || blocked
                                    ? pb.storno
                                    : pb.inkMuted),
                          ),
                        ),
                      ]),
                    ),
                ],
              ),
            ),
            // Owned: what it charges now. Unowned: its price, quietly.
            Text(
              owner == null
                  ? context.money(def.price)
                  : (mortgaged ? '—' : context.money(rent)),
              style: owner == null
                  ? archivo(14.5, FontWeight.w500, color: pb.inkMuted)
                  : archivo(16, FontWeight.w800, color: pb.ink),
            ),
          ]),
        ),
      ),
    );
  }
}

/// WCAG contrast ratio between two colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + .05) / (lo + .05);
}
