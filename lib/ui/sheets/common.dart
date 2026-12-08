import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/models/game_state.dart';
import '../../domain/models/player.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';

/// Opens a bottom sheet on security paper, sized to its content.
Future<T?> showPaperSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: builder(ctx),
        ),
      ),
    );

/// Standard sheet body: title, scrollable content, pinned actions.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: archivo(22, FontWeight.w800, color: pb.ink)),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(subtitle!,
                    style: archivo(14.5, FontWeight.w400,
                        color: pb.inkMuted, height: 1.35)),
              ),
          ]),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children),
          ),
        ),
        if (actions.isNotEmpty)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    actions[i],
                  ]
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Chooses one live player, shown as token + name chips.
class PlayerPicker extends StatelessWidget {
  const PlayerPicker({
    super.key,
    required this.state,
    required this.selected,
    required this.onSelected,
    this.exclude = const {},
    this.includeBank = false,
  });

  final GameState state;
  final String? selected;
  final ValueChanged<String> onSelected;
  final Set<String> exclude;
  final bool includeBank;

  @override
  Widget build(BuildContext context) {
    final players = state.livePlayers.where((p) => !exclude.contains(p.id));
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final Player p in players)
          ChoiceChip(
            avatar: TokenDot(p.colorIndex, active: p.id == selected),
            label: Text(p.name),
            selected: p.id == selected,
            showCheckmark: false,
            onSelected: (_) => onSelected(p.id),
          ),
        if (includeBank)
          ChoiceChip(
            avatar: const Icon(Icons.account_balance, size: 16),
            label: Text(context.l10n.theBank),
            selected: selected == GameState.bankId,
            showCheckmark: false,
            onSelected: (_) => onSelected(GameState.bankId),
          ),
      ],
    );
  }
}

/// Numeric money field with optional quick amounts.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label,
    this.quick = const [],
    this.autofocus = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? label;
  final List<int> quick;
  final bool autofocus;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: controller,
        autofocus: autofocus,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: archivo(26, FontWeight.w800),
        decoration: InputDecoration(labelText: label ?? context.l10n.amount),
        onChanged: (_) => onChanged?.call(),
      ),
      if (quick.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final q in quick)
            ActionChip(
              label: Text(context.money(q)),
              onPressed: () {
                controller.text = '$q';
                onChanged?.call();
              },
            ),
        ]),
      ],
    ]);
  }
}

int parseAmount(TextEditingController c) => int.tryParse(c.text) ?? 0;

/// Label above a field group inside a sheet.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text.toUpperCase(), style: caps(Pb.of(context).inkMuted)),
      );
}
