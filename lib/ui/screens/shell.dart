import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/prompt.dart';
import '../../net/lan_client.dart';
import '../../state/game_controller.dart';
import '../format/format.dart';
import '../sheets/plus_sheet.dart';
import '../sheets/prompt_dialog.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';
import 'deeds_screen.dart';
import 'passbook_screen.dart';
import 'play_together_screen.dart';
import 'table_screen.dart';
import 'trade_screen.dart';

/// The passbook cover: green bar with round, mode and undo; bottom nav on
/// phones, a rail on wide screens. Pending Romanian Mode prompts pop here.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int tab = 0;
  int? showingPrompt;

  void _maybePrompt(List<Prompt> prompts) {
    if (prompts.isEmpty || showingPrompt != null) return;
    final p = prompts.first;
    showingPrompt = p.id;
    // A microtask, not a post-frame callback: this may already be running
    // inside one, and no further frame is guaranteed.
    Future.microtask(() async {
      if (!mounted) return;
      await showPromptDialog(context, ref, p);
      showingPrompt = null;
      if (!mounted) return;
      _maybePrompt(ref.read(visiblePromptsProvider));
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _maybePrompt(ref.read(visiblePromptsProvider)));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(visiblePromptsProvider, (_, next) => _maybePrompt(next));
    final session = ref.watch(gameProvider)!;
    final net = ref.watch(netProvider);
    final s = session.state;
    final l = context.l10n;
    final pb = Pb.of(context);

    final pages = [
      TableScreen(
        onOpenTrade: () => setState(() => tab = 2),
        onOpenPassbook: () => setState(() => tab = 3),
      ),
      const DeedsScreen(),
      const TradeScreen(),
      const PassbookScreen(),
    ];

    final destinations = [
      (Icons.table_restaurant_outlined, Icons.table_restaurant, l.navTable),
      (Icons.style_outlined, Icons.style, l.navDeeds),
      (Icons.swap_horiz, Icons.swap_horiz, l.navTrade),
      (Icons.menu_book_outlined, Icons.menu_book, l.navPassbook),
    ];

    final appBar = AppBar(
      titleSpacing: 20,
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(l.roundN(s.round)),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: s.isRomanian ? pb.onCover : Colors.transparent,
              border: Border.all(color: pb.onCover.withValues(alpha: .7)),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              (s.isRomanian ? l.modeRomanian : l.modeVanilla).toUpperCase(),
              style: archivo(11, FontWeight.w800,
                  color: s.isRomanian ? pb.cover : pb.onCover, spacing: 1),
            ),
          ),
          if (net.role != NetRole.local) ...[
            const SizedBox(width: 10),
            const ConnectionChip(),
          ],
        ]),
      ),
      actions: [
        IconButton(
          tooltip: net.isClient ? l.undoHostOnly : l.undoLast,
          onPressed: session.canUndo
              ? () => ref.read(gameProvider.notifier).undo()
              : null,
          icon: const Icon(Icons.undo),
          color: pb.onCover,
          disabledColor: pb.onCoverMuted.withValues(alpha: .5),
        ),
        const LanguageButton(),
        PopupMenuButton<String>(
          tooltip: l.settings,
          iconColor: pb.onCover,
          onSelected: (v) async {
            if (v == 'plus') {
              await showPlusSheet(context);
              return;
            }
            if (v == 'together') {
              await PlayTogetherScreen.open(context);
              return;
            }
            if (v == 'names') {
              final c = ref.read(classicNamesProvider.notifier);
              c.set(!ref.read(classicNamesProvider));
              return;
            }
            if (v == 'leave') {
              await ref.read(gameProvider.notifier).leave();
              return;
            }
            if (v == 'new') {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(l.newGame),
                  content: Text(l.newGameConfirm),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(l.cancel)),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: pb.storno,
                          foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(l.newGame),
                    ),
                  ],
                ),
              );
              if (ok == true) ref.read(gameProvider.notifier).clear();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'together', child: Text(l.playTogether)),
            if (!net.isClient && ref.read(plusProvider).hasStore)
              PopupMenuItem(value: 'plus', child: Text(l.plusTitle)),
            CheckedPopupMenuItem(
              value: 'names',
              checked: ref.read(classicNamesProvider),
              child: Text(l.classicNames),
            ),
            if (net.isClient)
              PopupMenuItem(value: 'leave', child: Text(l.leaveTable))
            else
              PopupMenuItem(value: 'new', child: Text(l.newGame)),
          ],
        ),
      ],
    );

    return LayoutBuilder(builder: (context, c) {
      // Material medium width and up: rail instead of bottom bar.
      final wide = c.maxWidth >= 600;
      final lost = net.isClient && net.link == LinkState.failed;
      final body = Paper(
        child: Column(children: [
          if (lost)
            MaterialBanner(
              backgroundColor: pb.paperDeep,
              leading: Icon(Icons.link_off, color: pb.storno),
              content: Text(
                  joinErrorText(l, net.error ?? JoinError.unreachable),
                  style: archivo(15, FontWeight.w600, color: pb.ink)),
              actions: [
                TextButton(
                  onPressed: () => ref.read(gameProvider.notifier).leave(),
                  child: Text(l.leaveTable),
                ),
              ],
            ),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ]),
      );
      if (!wide) {
        return Scaffold(
          appBar: appBar,
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [
              for (final (icon, sel, label) in destinations)
                NavigationDestination(
                    icon: Icon(icon), selectedIcon: Icon(sel), label: label),
            ],
          ),
        );
      }
      return Scaffold(
        appBar: appBar,
        body: Row(children: [
          NavigationRail(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            labelType: NavigationRailLabelType.all,
            minWidth: 88,
            destinations: [
              for (final (icon, sel, label) in destinations)
                NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(sel),
                    label: Text(label)),
            ],
          ),
          Expanded(child: body),
        ]),
      );
    });
  }
}

/// EN / RO switch, persisted.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pb = Pb.of(context);
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      tooltip: context.l10n.language,
      initialValue: current,
      onSelected: (code) => ref.read(localeProvider.notifier).set(Locale(code)),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'en', child: Text('English')),
        PopupMenuItem(value: 'ro', child: Text('Română')),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Text(current.toUpperCase(),
            style: archivo(14, FontWeight.w800, color: pb.onCover, spacing: 1)),
      ),
    );
  }
}
