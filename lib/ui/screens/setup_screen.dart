import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/game_settings.dart';
import '../../state/game_controller.dart';
import '../format/format.dart';
import '../sheets/common.dart';
import '../sheets/plus_sheet.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'play_together_screen.dart';
import 'shell.dart';

/// Opening a new passbook: players, money, mode, house rules.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final names = [TextEditingController(), TextEditingController()];
  final startCash = TextEditingController(text: '1500');
  final goSalary = TextEditingController(text: '200');
  GameMode mode = GameMode.vanilla;
  HouseRules rules = const HouseRules();

  @override
  void dispose() {
    for (final c in [...names, startCash, goSalary]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> startAndHost() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.hostFailed;
    if (!await start()) return;
    if (!await ref.read(gameProvider.notifier).startHosting()) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      return;
    }
    await navigator.push(
        MaterialPageRoute<void>(builder: (_) => const PlayTogetherScreen()));
  }

  /// Picks Romanian Mode, through the Plus sheet if it's locked.
  Future<void> chooseRomanian() async {
    if (!ref.read(plusProvider).canStartRomanian &&
        !await showPlusSheet(context)) {
      return;
    }
    if (mounted) setState(() => mode = GameMode.romanian);
  }

  Future<bool> start() async {
    final l = context.l10n;
    final list = [
      for (var i = 0; i < names.length; i++)
        names[i].text.trim().isEmpty
            ? l.playerNameHint(i + 1)
            : names[i].text.trim()
    ];
    final settings = GameSettings(
      mode: mode,
      startingCash: int.tryParse(startCash.text) ?? 1500,
      goSalary: int.tryParse(goSalary.text) ?? 200,
      houseRules: rules,
    );
    final game = ref.read(gameProvider.notifier);
    if (game.start(list, settings)) return true;
    // Romanian Mode locked since it was picked (the free game went on
    // another start). Offer Plus, then try once more.
    if (await showPlusSheet(context)) return game.start(list, settings);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final canHost = ref.watch(lanServicesProvider).canHost;
    final plus = ref.watch(plusProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.setupTitle),
        actions: const [LanguageButton()],
      ),
      body: Paper(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                FieldLabel(l.setupPlayers),
                for (var i = 0; i < names.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      TokenDot(i, active: true, size: 16),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: names[i],
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: archivo(17, FontWeight.w600),
                          decoration: InputDecoration(
                              hintText: l.playerNameHint(i + 1)),
                        ),
                      ),
                      if (names.length > 2)
                        IconButton(
                          tooltip: l.removePlayer,
                          onPressed: () =>
                              setState(() => names.removeAt(i).dispose()),
                          icon: const Icon(Icons.close),
                        ),
                    ]),
                  ),
                if (names.length < 8)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () =>
                          setState(() => names.add(TextEditingController())),
                      icon: const Icon(Icons.add),
                      label: Text(l.addPlayer),
                    ),
                  ),
                FieldLabel(l.gameMode),
                _ModeChoice(
                  title: l.modeVanilla,
                  body: l.modeVanillaDesc,
                  selected: mode == GameMode.vanilla,
                  onTap: () => setState(() => mode = GameMode.vanilla),
                ),
                const SizedBox(height: 8),
                _ModeChoice(
                  title: l.modeRomanian,
                  body: l.modeRomanianDesc,
                  selected: mode == GameMode.romanian,
                  accent: pb.stamp,
                  badge: plus.unlocked
                      ? null
                      : _PlusBadge(locked: !plus.canStartRomanian),
                  onTap: chooseRomanian,
                ),
                FieldLabel(l.houseRules),
                _Rule(
                  title: l.ruleFreeParking,
                  body: l.ruleFreeParkingDesc,
                  value: rules.freeParkingPot,
                  onChanged: (v) =>
                      setState(() => rules = rules.copyWith(freeParkingPot: v)),
                ),
                _Rule(
                  title: l.ruleDoubleGo,
                  body: l.ruleDoubleGoDesc,
                  value: rules.doubleGoOnExact,
                  onChanged: (v) => setState(
                      () => rules = rules.copyWith(doubleGoOnExact: v)),
                ),
                _Rule(
                  title: l.ruleNoRentJail,
                  body: l.ruleNoRentJailDesc,
                  value: rules.noRentInJail,
                  onChanged: (v) =>
                      setState(() => rules = rules.copyWith(noRentInJail: v)),
                ),
                _Rule(
                  title: l.classicNames,
                  body: l.classicNamesDesc,
                  value: ref.watch(classicNamesProvider),
                  onChanged: (v) =>
                      ref.read(classicNamesProvider.notifier).set(v),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                      child: _NumberField(
                          controller: startCash, label: l.startingCash)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _NumberField(
                          controller: goSalary, label: l.goSalary)),
                ]),
                const SizedBox(height: 28),
                FilledButton(onPressed: start, child: Text(l.startGame)),
                FieldLabel(l.playTogether),
                Text(canHost ? l.playTogetherSetupHint : l.webJoinOnly,
                    style: archivo(14, FontWeight.w400,
                        color: pb.inkMuted, height: 1.35)),
                const SizedBox(height: 12),
                if (canHost) ...[
                  OutlinedButton.icon(
                    onPressed: startAndHost,
                    icon: const Icon(Icons.wifi_tethering),
                    label: Text(l.startAndHost),
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: () => PlayTogetherScreen.open(context),
                  icon: const Icon(Icons.login),
                  label: Text(l.joinSection),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeChoice extends StatelessWidget {
  const _ModeChoice({
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
    this.accent,
    this.badge,
  });

  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;
  final Color? accent;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final c = accent ?? Theme.of(context).colorScheme.primary;
    return Material(
      color: selected ? c.withValues(alpha: .1) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: selected ? c : pb.rule, width: selected ? 2 : 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? c : pb.inkMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(title,
                            style:
                                archivo(17, FontWeight.w800, color: pb.ink)),
                        if (badge != null) badge!,
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(body,
                        style: archivo(14, FontWeight.w400,
                            color: pb.inkMuted, height: 1.35)),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// "1st game free" while the free game lasts, then a Carnet Plus lock.
class _PlusBadge extends StatelessWidget {
  const _PlusBadge({required this.locked});
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: locked ? pb.stamp : Colors.transparent,
        border: Border.all(color: pb.stamp, width: 1.4),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (locked) ...[
          Icon(Icons.lock, size: 12, color: Theme.of(context).colorScheme.onSecondary),
          const SizedBox(width: 4),
        ],
        Text(
          (locked ? l.plusTitle : l.plusBadgeTrial).toUpperCase(),
          style: archivo(10.5, FontWeight.w800,
              color: locked ? Theme.of(context).colorScheme.onSecondary : pb.stamp, spacing: 1),
        ),
      ]),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(
      {required this.title,
      required this.body,
      required this.value,
      required this.onChanged});
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
      title: Text(title, style: archivo(16, FontWeight.w700, color: pb.ink)),
      subtitle:
          Text(body, style: archivo(13.5, FontWeight.w400, color: pb.inkMuted)),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.label});
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: archivo(18, FontWeight.w700),
        decoration: InputDecoration(labelText: label),
      );
}
