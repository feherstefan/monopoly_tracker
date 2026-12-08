import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/game_controller.dart';
import '../format/format.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'common.dart';

/// Opens the Carnet Plus sheet. Resolves true if Plus is unlocked when it
/// closes.
Future<bool> showPlusSheet(BuildContext context) async {
  await showPaperSheet<void>(context, (_) => const PlusSheet());
  if (!context.mounted) return false;
  return ProviderScope.containerOf(context).read(plusProvider).unlocked;
}

/// What Plus is, what it costs, and the two store buttons.
class PlusSheet extends ConsumerWidget {
  const PlusSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final plus = ref.watch(plusProvider);
    final c = ref.read(plusProvider.notifier);
    final busy = plus.busy != PlusBusy.none;

    final notice = switch (plus.notice) {
      PlusNotice.pending => l.plusPending,
      PlusNotice.failed => l.plusFailed,
      PlusNotice.nothingToRestore => l.plusNothingToRestore,
      PlusNotice.none => null,
    };

    Widget spinner() => SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2.2, color: pb.ink),
        );

    return SheetScaffold(
      title: l.plusTitle,
      subtitle: l.plusPitch,
      actions: plus.unlocked
          ? [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.done),
              ),
            ]
          : [
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: pb.stamp,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary),
                onPressed: busy ? null : c.buy,
                child: plus.busy == PlusBusy.buying
                    ? spinner()
                    : Text(plus.price == null
                        ? l.plusBuyNoPrice
                        : l.plusBuy(plus.price!)),
              ),
              TextButton(
                onPressed: busy ? null : c.restore,
                child: plus.busy == PlusBusy.restoring
                    ? spinner()
                    : Text(l.plusRestore),
              ),
            ],
      children: [
        if (plus.unlocked)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 14),
            child: Row(children: [
              Stamp(l.plusStampOwned, color: pb.credit, size: 15),
              const SizedBox(width: 14),
              Expanded(
                child: Text(l.plusOwned,
                    style: archivo(15, FontWeight.w600, color: pb.ink)),
              ),
            ]),
          ),
        const SizedBox(height: 4),
        _Perk(icon: Icons.gavel, text: l.plusPerkRules),
        _Perk(icon: Icons.wifi_tethering, text: l.plusPerkTable),
        _Perk(icon: Icons.check, text: l.plusPerkVanilla),
        if (!plus.unlocked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(plus.onTrial ? l.plusTrialNote : l.plusTrialUsed,
                style: archivo(14, FontWeight.w500,
                    color: pb.inkMuted, height: 1.35)),
          ),
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(notice,
                style: archivo(14, FontWeight.w600,
                    color: plus.notice == PlusNotice.pending
                        ? pb.ink
                        : pb.storno,
                    height: 1.35)),
          ),
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: pb.stamp),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: archivo(15, FontWeight.w500, color: pb.ink, height: 1.4)),
        ),
      ]),
    );
  }
}
