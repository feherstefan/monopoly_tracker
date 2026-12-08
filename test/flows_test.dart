import 'dart:convert';

import 'package:carnet/app.dart';
import 'package:carnet/data/game_storage.dart';
import 'package:carnet/domain/engine/game_engine.dart';
import 'package:carnet/domain/engine/random_source.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/game_state.dart';
import 'package:carnet/domain/models/ledger_entry.dart';
import 'package:carnet/domain/models/prompt.dart';
import 'package:carnet/net/lan_discovery.dart';
import 'package:carnet/net/lan_services.dart';
import 'package:carnet/state/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// LAN services that never touch a socket: binding "succeeds" in memory.
LanServices fakeLan({bool canHost = true}) => LanServices(
      canHost: canHost,
      canDiscover: false,
      bind: ({required port, required onPeer}) async =>
          LanServerBinding(port: port, close: () async {}),
      localAddresses: () async => const ['192.168.1.5'],
      deviceName: () => 'test',
      discovery: () => const NoDiscovery(),
      advertiser: () => const NoAdvertiser(),
    );

class FixedNet extends NetStatusNotifier {
  FixedNet(this.initial);
  final NetStatus initial;
  @override
  NetStatus build() => initial;
}

Future<void> pumpApp(WidgetTester tester,
    {GameState? saved,
    List<int> rolls = const [],
    LanServices? lan,
    NetStatus? net}) async {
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
      engineProvider.overrideWithValue(
          GameEngine(classic, random: ScriptedRandom(rolls))),
      lanServicesProvider.overrideWithValue(lan ?? fakeLan()),
      billingProvider.overrideWithValue(FakeBilling()),
      if (net != null) netProvider.overrideWith(() => FixedNet(net)),
    ],
    child: const CarnetApp(),
  ));
  await tester.pumpAndSettle();
}

GameState gameOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(CarnetApp)))
        .read(gameProvider)!
        .state;

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 300,
        scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('setting up a Romanian game opens the table', (tester) async {
    await pumpApp(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Ana');
    await tester.enterText(fields.at(1), 'Bogdan');
    await tapText(tester, 'Add player');
    await tester.enterText(find.byType(TextField).at(2), 'Cristi');
    await tapText(tester, 'Mod Românesc');
    await tapText(tester, 'Open the passbook');

    expect(find.text("Ana's turn"), findsOneWidget);
    expect(find.text('1,500'), findsWidgets);
    final s = gameOf(tester);
    expect(s.players.map((p) => p.name), ['Ana', 'Bogdan', 'Cristi']);
    expect(s.isRomanian, isTrue);
    expect(find.text('ANAF risk 5%'), findsOneWidget);
  });

  testWidgets('rent is quoted and paid from the sheet', (tester) async {
    final e = engineWith();
    final saved = give(newGame(e), 'p1', ['parkplace', 'boardwalk']);
    await pumpApp(tester, saved: saved);
    await tapText(tester, 'Pay rent');
    expect(find.text('Who landed where?'), findsOneWidget);
    await tapText(tester, 'Boardwalk');
    // Full set doubles the base 50.
    await tapText(tester, 'Pay 100');

    final s = gameOf(tester);
    expect(s.player('p0').cash, 1400);
    expect(s.player('p1').cash, 1600);
    expect(s.ledger.last.type, LedgerType.rent);
    expect(find.text('Who landed where?'), findsNothing);
  });

  testWidgets('a refused rent keeps the sheet open with the reason',
      (tester) async {
    final e = engineWith();
    final saved = give(newGame(e), 'p1', ['electriccompany']);
    await pumpApp(tester, saved: saved);
    await tapText(tester, 'Pay rent');
    await tapText(tester, 'Electric Company');
    await tester.enterText(find.byType(TextField).last, '1');
    await tester.pumpAndSettle();
    await tapText(tester, 'Pay 4');
    expect(find.text('Who landed where?'), findsOneWidget);
    expect(gameOf(tester).player('p0').cash, 1500);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('a trade swaps a deed for cash', (tester) async {
    final e = engineWith();
    final saved = give(newGame(e), 'p0', ['boardwalk']);
    await pumpApp(tester, saved: saved);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Trade'));
    await tester.pumpAndSettle();
    expect(find.text('ANA GIVES'), findsOneWidget);
    await tapText(tester, 'Boardwalk');
    final cash = find.widgetWithText(TextField, 'Cash');
    await tester.ensureVisible(cash.last);
    await tester.enterText(cash.last, '300');
    await tester.pumpAndSettle();
    await tapText(tester, 'Swap everything');

    final s = gameOf(tester);
    expect(s.deeds['boardwalk']!.ownerId, 'p1');
    expect(s.player('p0').cash, 1800);
    expect(s.player('p1').cash, 1200);
    expect(s.ledger.last.type, LedgerType.trade);
    expect(find.text('Trade printed'), findsOneWidget);
  });

  GameState audited() {
    final e = engineWith();
    return newGame(e, mode: GameMode.romanian)
        .updatePlayer(
            'p0',
            (p) =>
                p.copyWith(ro: p.ro.copyWith(evadedTotal: 200, auditRisk: 45)))
        .ask((id) => AuditPrompt(
            id: id,
            playerId: 'p0',
            evaded: 200,
            fine: 500,
            bribeCost: 175,
            bribeChance: 50));
  }

  testWidgets('ANAF audit: a lucky șpagă waives the fine', (tester) async {
    await pumpApp(tester, saved: audited(), rolls: [10]);
    expect(find.text('ANAF IS AT THE DOOR'), findsOneWidget);
    await tapText(tester, 'Șpagă · 175 · 50% odds');

    expect(find.text('ANAF IS AT THE DOOR'), findsNothing);
    final s = gameOf(tester);
    expect(s.player('p0').cash, 1325);
    expect(s.player('p0').ro.successfulBribes, 1);
    expect(s.player('p0').ro.evadedTotal, 0);
    expect(s.ledger.last.type, LedgerType.bribeSuccess);
    expect(find.text('ANAF risk 5%'), findsOneWidget);
  });

  testWidgets(
      'ANAF audit: a failed șpagă costs both and jails, undo returns '
      'the notice', (tester) async {
    await pumpApp(tester, saved: audited(), rolls: [90]);
    await tapText(tester, 'Șpagă · 175 · 50% odds');
    var s = gameOf(tester);
    expect(s.player('p0').cash, 1500 - 175 - 500);
    expect(s.player('p0').inJail, isTrue);

    await tester.tap(find.byTooltip('Undo last line'));
    await tester.pumpAndSettle();
    s = gameOf(tester);
    expect(s.prompts.single, isA<AuditPrompt>());
    expect(find.text('ANAF IS AT THE DOOR'), findsOneWidget);
  });

  testWidgets('hosting shows the address and code, then closes',
      (tester) async {
    await pumpApp(tester, saved: newGame(engineWith()));
    await tester.tap(find.byTooltip('Game menu'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Play together');
    await tapText(tester, 'Open the table');

    expect(find.text('192.168.1.5:47474'), findsOneWidget);
    final net =
        ProviderScope.containerOf(tester.element(find.byType(CarnetApp)))
            .read(netProvider);
    expect(net.role, NetRole.host);
    expect(find.text(net.roomCode!), findsOneWidget);
    expect(
        find.text('No phones yet. Others join with the address and code '
            'above.'),
        findsOneWidget);
    await tapText(tester, 'Bogdan');
    expect(
        ProviderScope.containerOf(tester.element(find.byType(CarnetApp)))
            .read(netProvider)
            .mySeat,
        'p1');

    await tapText(tester, 'Close the table');
    expect(find.text('Open the table'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('Host ·'), findsNothing);
  });

  testWidgets('join form validates before connecting; web copy without host',
      (tester) async {
    await pumpApp(tester, lan: fakeLan(canHost: false));
    expect(find.text('Start and open to Wi-Fi'), findsNothing);
    await tapText(tester, 'Join a table');
    expect(find.textContaining("can't host one"), findsOneWidget);
    expect(find.text('Open the table'), findsNothing);

    await tester.enterText(
        find.widgetWithText(TextField, 'Host address'), 'http://nope');
    await tapText(tester, 'Join');
    expect(find.textContaining("doesn't look like an address"), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextField, 'Host address'), '192.168.1.5');
    await tester.enterText(find.widgetWithText(TextField, 'Room code'), '12');
    await tapText(tester, 'Join');
    expect(find.text('The room code has 4 digits.'), findsOneWidget);
  });

  testWidgets('a seated phone hides other players\' ANAF secrets and prompts',
      (tester) async {
    final e = engineWith();
    var s = give(newGame(e, mode: GameMode.romanian), 'p0', ['boardwalk'],
        houses: 1);
    s = e.payRent(s, 'p1', 'boardwalk'); // Ana's tax decision is pending
    await pumpApp(tester,
        saved: s,
        net: const NetStatus(
            role: NetRole.client, link: LinkState.online, mySeat: 'p1'));
    expect(find.text('Ana pocketed 200 in rent'), findsNothing);
    expect(find.textContaining('ANAF risk'), findsNothing);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.byTooltip('Only the host can undo'), findsOneWidget);
  });

  testWidgets('the same table on a lone device shows both', (tester) async {
    final e = engineWith();
    var s = give(newGame(e, mode: GameMode.romanian), 'p0', ['boardwalk'],
        houses: 1);
    s = e.payRent(s, 'p1', 'boardwalk');
    await pumpApp(tester, saved: s);
    expect(find.text('Ana pocketed 200 in rent'), findsOneWidget);
    expect(find.text('ANAF risk 5%'), findsOneWidget);
  });
}
