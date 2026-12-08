import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carnet/app.dart';
import 'package:carnet/data/game_storage.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/game_state.dart';
import 'package:carnet/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Future<void> pumpApp(WidgetTester tester, {GameState? saved}) async {
  SharedPreferences.setMockInitialValues({
    if (saved != null)
      'game.v1': jsonEncode({'state': saved.toJson(), 'undo': []}),
    'locale': 'en',
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      boardProvider.overrideWithValue(classic),
      storageProvider.overrideWithValue(GameStorage(prefs)),
      billingProvider.overrideWithValue(FakeBilling()),
    ],
    child: const CarnetApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no saved game opens setup', (tester) async {
    await pumpApp(tester);
    expect(find.text('New game'), findsOneWidget);
    expect(find.text('Mod Românesc'), findsOneWidget);
  });

  testWidgets('a pending prompt reopens after restart', (tester) async {
    final e = engineWith();
    var s = give(newGame(e, mode: GameMode.romanian), 'p0', ['boardwalk'],
        houses: 1);
    s = e.payRent(s, 'p1', 'boardwalk');
    await pumpApp(tester, saved: s);
    expect(find.text('Ana pocketed 200 in rent'), findsOneWidget);
    await tester.tap(find.textContaining('Evade'));
    await tester.pumpAndSettle();
    expect(find.textContaining('pocketed'), findsNothing);
    expect(find.text('ANAF risk 15%'), findsOneWidget);
  });

  testWidgets('pass GO pays 200 and undo strikes it', (tester) async {
    final e = engineWith();
    await pumpApp(tester, saved: newGame(e));
    await tester.tap(find.text('Pass GO'));
    await tester.pumpAndSettle();
    expect(find.text('1,700'), findsWidgets);
    await tester.tap(find.byTooltip('Undo last line'));
    await tester.pumpAndSettle();
    expect(find.text('1,500'), findsWidgets);
  });
}
