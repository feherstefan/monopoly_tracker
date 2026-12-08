import 'dart:math';

import 'package:carnet/domain/commands/game_command.dart';
import 'package:carnet/domain/engine/rule_error.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/ledger_entry.dart';
import 'package:carnet/domain/engine/game_engine.dart';
import 'package:carnet/domain/engine/random_source.dart';
import 'package:carnet/domain/models/prompt.dart';
import 'package:carnet/net/lan_client.dart';
import 'package:carnet/net/lan_discovery.dart';
import 'package:carnet/net/lan_server_io.dart' as io;
import 'package:carnet/net/lan_services.dart';
import 'package:carnet/net/protocol.dart';
import 'package:carnet/state/backends.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'helpers.dart';

/// Real sockets on localhost, no mDNS.
LanServices testServices() => LanServices(
      canHost: true,
      canDiscover: false,
      bind: io.bindLanServer,
      localAddresses: () async => const ['127.0.0.1'],
      deviceName: () => 'test',
      discovery: () => const NoDiscovery(),
      advertiser: () => const NoAdvertiser(),
    );

Future<void> eventually(bool Function() condition,
    {Duration timeout = const Duration(seconds: 5)}) async {
  final end = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(end)) {
      fail('condition not met within $timeout');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// A client whose sockets the test can cut, to simulate Wi-Fi drops.
class Phone {
  Phone(int port, String code, {String name = 'phone'}) {
    backend = ClientBackend(LanClient(
      uri: Uri.parse('ws://127.0.0.1:$port$lanPath'),
      room: code,
      name: name,
      connector: (uri) {
        final ch = WebSocketChannel.connect(uri);
        sockets.add(ch);
        return ch;
      },
      pingEvery: const Duration(milliseconds: 100),
      deadAfter: const Duration(seconds: 2),
      maxBackoff: const Duration(milliseconds: 200),
    ));
  }

  late final ClientBackend backend;
  final List<WebSocketChannel> sockets = [];

  NetStatus get status => backend.status;
  GameSession? get session => backend.session;
  Future<JoinError?> connect() => backend.connect();
  Future<CommandOutcome> send(GameCommand c) => backend.submit(c);
  void cut() => sockets.last.sink.close();
}

/// Always rolls the top value: no dosar, audits hit the last seat.
class Highest implements RandomSource {
  @override
  int nextInt(int max) => max - 1;
}

void main() {
  late LocalBackend local;
  late HostBackend host;
  late int port;
  late String code;
  final phones = <Phone>[];

  Phone phone([String name = 'phone']) {
    final p = Phone(port, code, name: name);
    phones.add(p);
    return p;
  }

  setUp(() async {
    final e = GameEngine(classic, random: Highest()); // no dosar ever
    local = LocalBackend(engine: e);
    local.start(['Ana', 'Bogdan', 'Cristi'],
        const GameSettings(mode: GameMode.romanian));
    host = HostBackend(local, testServices(),
        port: 0,
        random: Random(7),
        heartbeat: const Duration(milliseconds: 100),
        deadAfter: const Duration(seconds: 2));
    await host.start();
    port = host.boundPort!;
    code = host.status.roomCode!;
  });

  tearDown(() async {
    for (final p in phones) {
      await p.backend.close();
    }
    phones.clear();
    await host.close();
  });

  test('host publishes its address and a 4-digit room code', () {
    expect(isRoomCode(code), isTrue);
    expect(host.status.addresses, ['127.0.0.1:$port']);
    expect(host.status.role, NetRole.host);
  });

  test('wrong room code is rejected', () async {
    final p = Phone(port, code == '0000' ? '1111' : '0000');
    phones.add(p);
    expect(await p.connect(), JoinError.badRoom);
    expect(p.status.link, LinkState.failed);
  });

  test('nothing listening is unreachable', () async {
    await host.close();
    final p = phone();
    expect(await p.connect(), JoinError.unreachable);
  });

  test('two phones claim seats, sync state, and get rule errors', () async {
    final a = phone('a'), b = phone('b');
    expect(await a.connect(), isNull);
    expect(await b.connect(), isNull);
    expect(a.session!.state.players.map((p) => p.name),
        ['Ana', 'Bogdan', 'Cristi']);

    expect(await a.backend.claimSeat('p0'), isTrue);
    expect(await b.backend.claimSeat('p0'), isFalse, reason: 'taken');
    expect(await b.backend.claimSeat('p1'), isTrue);
    await eventually(() =>
        host.status.peers.map((d) => d.seat).toSet().containsAll(['p0', 'p1']));
    await eventually(() => b.status.takenSeats.contains('p0'));

    final ok = await a.send(GameCommand.collectGo('p0'));
    expect(ok, (error: null, fault: null));
    // State arrives before the result, so the sender is already in sync.
    expect(a.session!.state.player('p0').cash, 1700);
    await eventually(() => b.session!.state.player('p0').cash == 1700);
    expect(local.session!.state.player('p0').cash, 1700);
    expect(host.status.peers.length, 2);

    final refused =
        await b.send(GameCommand.auctionSale('p1', 'boardwalk', 99999));
    expect(refused.error, RuleError.insufficientCash);
    expect(local.session!.state.deeds, isEmpty);

    // Client commands join the host's undo stack; only the host undoes.
    b.backend.undo();
    expect(local.session!.state.player('p0').cash, 1700);
    expect(a.session!.hostCanUndo, isTrue);
    host.undo();
    await eventually(() => a.session!.state.player('p0').cash == 1500);
    await eventually(() => b.session!.struck.isNotEmpty);
  });

  test('hidden Romanian stats and tax decisions stay on their own phone',
      () async {
    final a = phone('a'), b = phone('b');
    await a.connect();
    await b.connect();
    await a.backend.claimSeat('p0');
    await b.backend.claimSeat('p1');

    await a.send(GameCommand.buyProperty('p0', 'boardwalk'));
    await b.send(GameCommand.payRent('p1', 'boardwalk'));
    await eventually(() => a.session!.state.prompts.isNotEmpty);
    final tax = a.session!.state.prompts.single as TaxPrompt;

    // Routing: Ana's phone asks; Bogdan's phone and the host don't.
    expect(a.status.showsPrompt(tax), isTrue);
    await eventually(() => b.session!.state.prompts.isNotEmpty);
    expect(b.status.showsPrompt(b.session!.state.prompts.single), isFalse);
    expect(
        host.status.showsPrompt(local.session!.state.prompts.single), isFalse);

    // Someone else's decision is refused.
    final stolen = await b.send(GameCommand.resolveTax(tax.id, declare: true));
    expect(stolen.fault, NetFault.forbidden);

    final evaded = await a.send(GameCommand.resolveTax(tax.id, declare: false));
    expect(evaded, (error: null, fault: null));
    final mine = a.session!.state.player('p0').ro;
    expect(mine.evadedTotal, 8);
    expect(mine.auditRisk, 15);

    await eventually(() => b.session!.state.prompts.isEmpty);
    final seenByB = b.session!.state.player('p0').ro;
    expect(seenByB.evadedTotal, 0);
    expect(seenByB.auditRisk, 0);
    expect(b.status.showsSecretsOf('p0'), isFalse);
    expect(b.status.showsSecretsOf('p1'), isTrue);
    final line = b.session!.state.ledger.last;
    expect(line.type, LedgerType.taxEvaded);
    expect(isSealed(line), isTrue);
    expect(line.amount, 0);
    expect(isSealed(a.session!.state.ledger.last), isFalse);

    // The host holds the truth.
    expect(local.session!.state.player('p0').ro.evadedTotal, 8);
  });

  test('an unheld seat\'s prompt goes to the host', () async {
    final a = phone('a');
    await a.connect();
    await a.backend.claimSeat('p0');
    await local.submit(GameCommand.buyProperty('p2', 'boardwalk'));
    await local.submit(GameCommand.payRent('p0', 'boardwalk'));
    final tax = local.session!.state.prompts.single;
    expect(tax.playerId, 'p2');
    expect(host.status.showsPrompt(tax), isTrue);
    await eventually(() => a.session!.state.prompts.isNotEmpty);
    expect(a.status.showsPrompt(a.session!.state.prompts.single), isFalse);

    // Macro notices show everywhere; a client hides them only for itself.
    while (local.session!.state.round < 7) {
      await local.submit(GameCommand.endTurn());
    }
    final macroPrompt =
        local.session!.state.prompts.whereType<MacroPrompt>().single;
    expect(host.status.showsPrompt(macroPrompt), isTrue);
    await eventually(() =>
        a.session!.state.prompts.length == local.session!.state.prompts.length);
    expect(a.status.showsPrompt(macroPrompt), isTrue);
    final dismiss = await a.send(GameCommand.dismissPrompt(macroPrompt.id));
    expect(dismiss.fault, NetFault.forbidden);
    a.backend.dismissLocally(macroPrompt.id);
    expect(a.status.showsPrompt(macroPrompt), isFalse);
    expect(host.status.showsPrompt(macroPrompt), isTrue);
    await local.submit(GameCommand.dismissPrompt(macroPrompt.id));
    await eventually(
        () => !a.session!.state.prompts.any((p) => p.id == macroPrompt.id));
    expect(a.status.dismissed, isEmpty);
  });

  test('a dropped phone reconnects to the same seat; late joiners catch up',
      () async {
    final a = phone('a');
    await a.connect();
    await a.backend.claimSeat('p0');
    await local.submit(GameCommand.collectGo('p1'));

    a.cut();
    await eventually(() => a.status.link == LinkState.reconnecting);
    // While away, the host takes Ana's decisions.
    await eventually(() => host.status.peers.single.online == false);
    await local.submit(GameCommand.collectGo('p2'));
    await eventually(() => a.status.link == LinkState.online);
    expect(a.status.mySeat, 'p0');
    await eventually(() => a.session!.state.player('p2').cash == 1700);
    expect(host.status.peers.length, 1, reason: 'same device, not a new one');

    final late = phone('late');
    expect(await late.connect(), isNull);
    expect(late.session!.state.player('p1').cash, 1700);
    expect(late.session!.state.player('p2').cash, 1700);
  });

  test('kick and close end the connection for good', () async {
    final a = phone('a'), b = phone('b');
    await a.connect();
    await b.connect();
    await eventually(() => host.status.peers.length == 2);
    final bId = host.status.peers.firstWhere((d) => d.name == 'b').id;
    host.kick(bId);
    await eventually(() => b.status.link == LinkState.failed);
    expect(b.status.error, JoinError.kicked);
    expect(await b.send(GameCommand.endTurn()),
        (error: null, fault: NetFault.offline));

    await host.close();
    await eventually(() => a.status.link == LinkState.failed);
    expect(a.status.error, JoinError.hostClosed);
  });

  test('a host device can sit as a player', () async {
    final a = phone('a');
    await a.connect();
    await a.backend.claimSeat('p0');
    await eventually(() => host.status.takenSeats.contains('p0'));
    expect(host.setSeat('p0'), isFalse);
    expect(host.setSeat('p2'), isTrue);
    expect(host.status.mySeat, 'p2');
    expect(host.status.showsSecretsOf('p1'), isFalse);
    await eventually(() => a.status.takenSeats.contains('p2'));
    expect(await a.backend.claimSeat('p2'), isFalse);
  });
}
