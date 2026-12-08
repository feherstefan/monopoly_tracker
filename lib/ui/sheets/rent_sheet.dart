import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/commands/game_command.dart';
import '../../domain/models/board.dart';
import '../../state/game_controller.dart';
import '../actions.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'common.dart';

/// Pay rent: pick the payer and the deed they landed on; the rent is quoted
/// live with its rule, and paid in one tap.
class RentSheet extends ConsumerStatefulWidget {
  const RentSheet({super.key});

  @override
  ConsumerState<RentSheet> createState() => _RentSheetState();
}

class _RentSheetState extends ConsumerState<RentSheet> {
  String? payer;
  String? propertyId;
  final dice = TextEditingController();

  @override
  void dispose() {
    dice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = watchGame(ref);
    final board = ref.watch(boardProvider);
    final eco = ref.watch(engineProvider).economy;
    final l = context.l10n;
    final pb = Pb.of(context);
    payer ??= s.activePlayer.id;

    final deeds = board.properties
        .where((p) => s.deeds[p.id] != null && s.deeds[p.id]!.ownerId != payer)
        .toList();
    final selected = propertyId == null ? null : board[propertyId!];
    final isUtility = selected?.kind == PropertyKind.utility;
    final quote = selected == null
        ? null
        : eco.rent(s, selected.id, dice: int.tryParse(dice.text) ?? 0);

    return SheetScaffold(
      title: l.payRentTitle,
      actions: [
        FilledButton(
          onPressed: selected == null
              ? null
              : () async {
                  final ok = await act(
                      context,
                      ref,
                      GameCommand.payRent(payer!, selected.id,
                          dice: int.tryParse(dice.text) ?? 0));
                  if (ok && context.mounted) Navigator.pop(context);
                },
          child: Text(quote == null
              ? l.pickDeed
              : l.payAmount(context.money(quote.amount))),
        ),
      ],
      children: [
        FieldLabel(l.payer),
        PlayerPicker(
          state: s,
          selected: payer,
          onSelected: (id) => setState(() {
            payer = id;
            if (propertyId != null && s.deeds[propertyId]?.ownerId == id) {
              propertyId = null;
            }
          }),
        ),
        FieldLabel(l.property),
        if (deeds.isEmpty)
          Text(l.noRentableDeeds,
              style: archivo(15, FontWeight.w400, color: pb.inkMuted)),
        for (final p in deeds)
          _DeedChoice(
            def: p,
            ownerName: s.player(s.deeds[p.id]!.ownerId).name,
            ownerColor: s.player(s.deeds[p.id]!.ownerId).colorIndex,
            rent: p.kind == PropertyKind.utility
                ? null
                : eco.rent(s, p.id).amount,
            selected: p.id == propertyId,
            onTap: () => setState(() => propertyId = p.id),
          ),
        if (isUtility) ...[
          FieldLabel(l.diceTotal),
          TextField(
            controller: dice,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: archivo(24, FontWeight.w800),
            decoration: const InputDecoration(hintText: '2–12'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ],
    );
  }
}

class _DeedChoice extends StatelessWidget {
  const _DeedChoice({
    required this.def,
    required this.ownerName,
    required this.ownerColor,
    required this.rent,
    required this.selected,
    required this.onTap,
  });

  final PropertyDef def;
  final String ownerName;
  final int ownerColor;
  final int? rent;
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
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              GroupSwatch(groupColor(def.group)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(def.name,
                          style: archivo(15.5, FontWeight.w700, color: pb.ink)),
                      Row(children: [
                        TokenDot(ownerColor, size: 9),
                        const SizedBox(width: 5),
                        Text(ownerName,
                            style: archivo(13, FontWeight.w500,
                                color: pb.inkMuted)),
                      ]),
                    ]),
              ),
              if (rent != null)
                Text(context.money(rent!),
                    style: archivo(17, FontWeight.w800, color: pb.ink)),
            ]),
          ),
        ),
      ),
    );
  }
}
