import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/gen/app_localizations.dart';
import 'state/game_controller.dart';
import 'ui/screens/setup_screen.dart';
import 'ui/screens/shell.dart';
import 'ui/theme/passbook_theme.dart';

class MonopolyApp extends ConsumerWidget {
  const MonopolyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasGame = ref.watch(gameProvider.select((s) => s != null));
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: hasGame ? const Shell() : const SetupScreen(),
    );
  }
}
