import 'package:carnet/app.dart';
import 'package:carnet/data/billing.dart';
import 'package:carnet/data/game_storage.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/state/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const romanian = GameSettings(mode: GameMode.romanian);
const vanilla = GameSettings();
const names = ['Ana', 'Bogdan'];

Future<(ProviderContainer, SharedPreferences)> make(Billing billing,
    {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    boardProvider.overrideWithValue(classic),
    storageProvider.overrideWithValue(GameStorage(p)),
    billingProvider.overrideWithValue(billing),
  ]);
  addTearDown(c.dispose);
  c.read(plusProvider); // starts listening to the store
  return (c, p);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('the first Romanian game is free, the second needs Plus', () async {
    final (c, prefs) = await make(FakeBilling());
    final game = c.read(gameProvider.notifier);
    expect(c.read(plusProvider).onTrial, isTrue);

    expect(game.start(names, romanian), isTrue);
    expect(c.read(gameProvider)!.state.isRomanian, isTrue);
    expect(prefs.getBool('plus.trialUsed'), isTrue);

    expect(game.start(names, romanian), isFalse);
    expect(c.read(gameProvider)!.state.isRomanian, isTrue,
        reason: 'a refused start leaves the current game alone');
    expect(game.start(names, vanilla), isTrue,
        reason: 'Vanilla Mode is always free');
  });

  test('a vanilla game does not spend the free Romanian game', () async {
    final (c, _) = await make(FakeBilling());
    c.read(gameProvider.notifier).start(names, vanilla);
    expect(c.read(plusProvider).onTrial, isTrue);
  });

  test('buying Plus unlocks Romanian Mode and is remembered', () async {
    final billing = FakeBilling(onBuy: BillingEvent.owned);
    final (c, prefs) =
        await make(billing, prefs: {'plus.trialUsed': true});
    expect(c.read(plusProvider).canStartRomanian, isFalse);

    await c.read(plusProvider.notifier).buy();
    await settle();
    expect(c.read(plusProvider).unlocked, isTrue);
    expect(prefs.getBool('plus.owned'), isTrue);
    expect(c.read(gameProvider.notifier).start(names, romanian), isTrue);
    expect(prefs.getBool('plus.trialUsed'), isTrue);

    final (again, _) = await make(FakeBilling(),
        prefs: {'plus.owned': true, 'plus.trialUsed': true});
    expect(again.read(plusProvider).unlocked, isTrue);
  });

  test('a pending purchase says so and unlocks once confirmed', () async {
    final billing = FakeBilling(onBuy: BillingEvent.pending);
    final (c, _) = await make(billing);
    await c.read(plusProvider.notifier).buy();
    await settle();
    expect(c.read(plusProvider).notice, PlusNotice.pending);
    expect(c.read(plusProvider).owned, isFalse);
    billing.emit(BillingEvent.owned);
    await settle();
    expect(c.read(plusProvider).owned, isTrue);
    expect(c.read(plusProvider).notice, PlusNotice.none);
  });

  test('a canceled purchase changes nothing; a failed one says so', () async {
    final billing = FakeBilling(onBuy: BillingEvent.canceled);
    final (c, _) = await make(billing);
    final plus = c.read(plusProvider.notifier);
    await plus.buy();
    await settle();
    expect(c.read(plusProvider).busy, PlusBusy.none);
    expect(c.read(plusProvider).notice, PlusNotice.none);
    billing.onBuy = BillingEvent.failed;
    await plus.buy();
    await settle();
    expect(c.read(plusProvider).notice, PlusNotice.failed);
    expect(c.read(plusProvider).owned, isFalse);
  });

  test('restore finds a purchase, or says there is none', () async {
    final found = FakeBilling(onRestore: BillingEvent.owned);
    final (c, _) = await make(found);
    await c.read(plusProvider.notifier).restore();
    await settle();
    expect(c.read(plusProvider).owned, isTrue);

    final (c2, _) = await make(FakeBilling());
    await c2
        .read(plusProvider.notifier)
        .restore(wait: const Duration(milliseconds: 10));
    expect(c2.read(plusProvider).busy, PlusBusy.restoring);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(c2.read(plusProvider).busy, PlusBusy.none);
    expect(c2.read(plusProvider).notice, PlusNotice.nothingToRestore);
  });

  test('Play restores quietly at launch: only a found purchase shows',
      () async {
    final quiet =
        FakeBilling(restoresSilently: true, onRestore: BillingEvent.failed);
    final (c, _) = await make(quiet);
    await settle();
    expect(quiet.restores, 1);
    expect(c.read(plusProvider).notice, PlusNotice.none);

    final owner =
        FakeBilling(restoresSilently: true, onRestore: BillingEvent.owned);
    final (c2, _) = await make(owner);
    await settle();
    expect(c2.read(plusProvider).owned, isTrue);

    final known = FakeBilling(restoresSilently: true);
    await make(known, prefs: {'plus.owned': true});
    expect(known.restores, 0, reason: 'already owned: no need to ask');
  });

  test('without a store Plus is unlocked and nothing is spent', () async {
    final (c, prefs) = await make(FakeBilling(hasStore: false),
        prefs: {'plus.trialUsed': true});
    expect(c.read(plusProvider).unlocked, isTrue);
    expect(c.read(gameProvider.notifier).start(names, romanian), isTrue);
    expect(prefs.getBool('plus.owned'), isNull);
  });

  testWidgets('a locked Romanian Mode opens Plus and unlocks in place',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'locale': 'en', 'plus.trialUsed': true});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        boardProvider.overrideWithValue(classic),
        storageProvider.overrideWithValue(GameStorage(prefs)),
        billingProvider
            .overrideWithValue(FakeBilling(onBuy: BillingEvent.owned)),
      ],
      child: const CarnetApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('CARNET PLUS'), findsOneWidget, reason: 'lock badge');
    await tester.tap(find.text('Mod Românesc'));
    await tester.pumpAndSettle();
    expect(find.text('Unlock for 14,99 lei'), findsOneWidget);
    expect(find.textContaining('Only the host needs it'), findsOneWidget);

    await tester.tap(find.text('Unlock for 14,99 lei'));
    await tester.pumpAndSettle();
    expect(find.text('ACHITAT'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('CARNET PLUS'), findsNothing);
    await tester.scrollUntilVisible(find.text('Open the passbook'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Open the passbook'));
    await tester.pumpAndSettle();
    final c =
        ProviderScope.containerOf(tester.element(find.byType(CarnetApp)));
    expect(c.read(gameProvider)!.state.isRomanian, isTrue);
  });

  testWidgets('the free game shows its badge and starts without a sheet',
      (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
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
    expect(find.text('1ST GAME FREE'), findsOneWidget);
    await tester.tap(find.text('Mod Românesc'));
    await tester.pumpAndSettle();
    expect(find.text('Carnet Plus'), findsNothing);
  });
}
