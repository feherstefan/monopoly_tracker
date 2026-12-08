import 'dart:async';
import 'dart:convert';

import 'package:carnet/domain/commands/game_command.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/game_state.dart';
import 'package:carnet/domain/models/ledger_entry.dart';
import 'package:carnet/domain/models/prompt.dart';
import 'package:carnet/net/lan_host.dart';
import 'package:carnet/net/protocol.dart';
import 'package:carnet/state/backends.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// An in-memory connection: the test plays the client.
class FakeSocket implements PeerSocket {
  final incoming = StreamController<Object?>();
  final sent = <Map<String, dynamic>>[];
  bool closed = false;

  @override
  Stream<Object?> get frames => incoming.stream;

  @override
  void send(String frame) =>
      sent.add(jsonDecode(frame) as Map<String, dynamic>);

  @override
  Future<void> close() async {
    closed = true;
    await incoming.close();
  }

  @override
  String get remoteAddress => '10.0.0.9';

  void say(Map<String, Object?> m) => incoming.add(jsonEncode(m));

  Map<String, dynamic> last(String type) =>
      sent.lastWhere((m) => m['t'] == type);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('addresses and codes', () {
    test('parses what people type', () {
      expect(parseHostAddress('192.168.1.20:5000').toString(),
          'ws://192.168.1.20:5000/carnet');
      expect(parseHostAddress(' 192.168.1.20 ').toString(),
          'ws://192.168.1.20:$defaultLanPort/carnet');
      expect(parseHostAddress('ws://host.local:1/x')!.path, lanPath);
      expect(parseHostAddress(''), isNull);
      expect(parseHostAddress('http://x:1'), isNull);
      expect(parseHostAddress('::::'), isNull);
    });

    test('room codes are four digits', () {
      expect(isRoomCode('0042'), isTrue);
      expect(isRoomCode('42'), isFalse);
      expect(isRoomCode('abcd'), isFalse);
      for (var i = 0; i < 50; i++) {
        expect(isRoomCode(newRoomCode()), isTrue);
      }
    });

    test('decodeMsg ignores junk', () {
      expect(decodeMsg('nope'), isNull);
      expect(decodeMsg('[1]'), isNull);
      expect(decodeMsg('{"x":1}'), isNull);
      expect(decodeMsg(42), isNull);
      expect(decodeMsg('{"t":"ping"}'), {'t': 'ping'});
    });
  });

  group('redaction', () {
    GameState secretive() {
      final e = engineWith([99, 99]);
      var s = newGame(e, mode: GameMode.romanian);
      s = give(s, 'p0', ['parkplace', 'boardwalk']);
      s = e.romanian.buildFaraFactura(s, 'p0', 'boardwalk');
      s = e.payRent(s, 'p1', 'boardwalk');
      s = e.romanian.resolveTax(s, s.prompts.single.id, declare: false);
      s = s.updatePlayer(
          'p0', (p) => p.copyWith(ro: p.ro.copyWith(successfulBribes: 2)));
      return s.ask((id) => AuditPrompt(
          id: id,
          playerId: 'p0',
          evaded: 60,
          fine: 220,
          bribeCost: 77,
          bribeChance: 30));
    }

    test('hides other players\' risk, evasion, bribes and ANAF numbers', () {
      final s = secretive();
      final forP1 = redactFor(s, 'p1');
      final p0 = forP1.player('p0').ro;
      expect([p0.auditRisk, p0.evadedTotal, p0.successfulBribes], [0, 0, 0]);
      final audit = forP1.prompts.single as AuditPrompt;
      expect([audit.evaded, audit.fine, audit.bribeCost], [0, 0, 0]);
      final build =
          forP1.ledger.firstWhere((e) => e.type == LedgerType.buildHouse);
      expect(build.detail.containsKey('faraFactura'), isFalse);
      expect(build.detail.containsKey('risk'), isFalse);
      expect(build.detail['houses'], 1);
      expect(isSealed(forP1.ledger.last), isTrue);
      // Public facts survive.
      expect(forP1.player('p0').cash, s.player('p0').cash);
      expect(forP1.deeds.length, s.deeds.length);
    });

    test('keeps the seat\'s own secrets; spectators see none', () {
      final s = secretive();
      final forP0 = redactFor(s, 'p0');
      expect(jsonEncode(forP0.player('p0').toJson()),
          jsonEncode(s.player('p0').toJson()));
      expect(jsonEncode(forP0.ledger.map((e) => e.toJson()).toList()),
          jsonEncode(s.ledger.map((e) => e.toJson()).toList()));
      expect(jsonEncode(forP0.prompts.single.toJson()),
          jsonEncode(s.prompts.single.toJson()));
      expect(redactFor(s, null).player('p0').ro.evadedTotal, 0);
    });

    test('vanilla games have nothing to hide', () {
      final s = newGame(engineWith());
      expect(identical(redactFor(s, null), s), isTrue);
    });
  });

  group('prompt routing', () {
    const tax = TaxPrompt(id: 1, playerId: 'p0', rent: 10, tax: 2);
    const macro = MacroPrompt(id: 2, playerId: 'p1');

    test('a lone device shows everything', () {
      const net = NetStatus();
      expect(net.showsPrompt(tax), isTrue);
      expect(net.showsPrompt(macro), isTrue);
      expect(net.showsSecretsOf('p3'), isTrue);
    });

    test('the host shows decisions no connected phone holds', () {
      const held = NetStatus(role: NetRole.host, peers: [
        PeerInfo(id: 'd1', name: 'a', online: true, seat: 'p0'),
      ]);
      const away = NetStatus(role: NetRole.host, peers: [
        PeerInfo(id: 'd1', name: 'a', online: false, seat: 'p0'),
      ]);
      expect(held.showsPrompt(tax), isFalse);
      expect(away.showsPrompt(tax), isTrue);
      expect(held.showsPrompt(macro), isTrue);
    });

    test('a client shows only its seat, plus undismissed notices', () {
      const seated = NetStatus(role: NetRole.client, mySeat: 'p0');
      const other = NetStatus(role: NetRole.client, mySeat: 'p1');
      const done =
          NetStatus(role: NetRole.client, mySeat: 'p1', dismissed: {2});
      expect(seated.showsPrompt(tax), isTrue);
      expect(other.showsPrompt(tax), isFalse);
      expect(other.showsPrompt(macro), isTrue);
      expect(done.showsPrompt(macro), isFalse);
      expect(other.showsSecretsOf('p0'), isFalse);
    });
  });

  group('LanHost over a fake socket', () {
    late LocalBackend local;
    late LanHost host;

    setUp(() {
      local = LocalBackend(engine: engineWith());
      local.start(['Ana', 'Bogdan'], const GameSettings());
      host = LanHost(
        roomCode: '1234',
        snapshot: () => HostSnapshot(
            state: local.session!.state, canUndo: local.session!.canUndo),
        onCommand: (c) {
          final err = local.applyNow(c);
          if (err != null) throw Exception(err.name);
        },
      );
    });

    tearDown(() => host.close());

    Future<FakeSocket> joined() async {
      final s = FakeSocket();
      host.attach(s);
      s.say({
        't': 'hello',
        'proto': protocolVersion,
        'room': '1234',
        'clientId': 'c1',
        'name': 'Phone',
        'seat': 'p1',
      });
      await settle();
      return s;
    }

    test('welcome, seat from hello, then state and roster', () async {
      final s = await joined();
      expect(s.sent.map((m) => m['t']), ['welcome', 'state', 'roster']);
      expect(s.sent.first['seat'], 'p1');
      expect(host.peers.single.address, '10.0.0.9');
    });

    test('rejects a protocol mismatch', () async {
      final s = FakeSocket();
      host.attach(s);
      s.say({'t': 'hello', 'proto': 99, 'room': '1234', 'clientId': 'x'});
      await settle();
      expect(s.last('reject')['reason'], 'protocol');
      expect(s.closed, isTrue);
    });

    test('answers ping, unknown and malformed commands', () async {
      final s = await joined();
      s.say({'t': 'ping'});
      s.say({
        't': 'cmd',
        'id': 1,
        'cmd': {'op': 'teleport'}
      });
      s.say({
        't': 'cmd',
        'id': 2,
        'cmd': {
          'op': 'transfer',
          'args': {'from': 'p0'}
        }
      });
      s.say({
        't': 'cmd',
        'id': 3,
        'cmd': {
          'op': 'repayLoan',
          'args': {'loanId': 'nope', 'amount': 1}
        }
      });
      s.say({'t': 'cmd', 'id': 4, 'cmd': GameCommand.endTurn().toJson()});
      await settle();
      final results = s.sent.where((m) => m['t'] == 'result').toList();
      expect(s.sent.any((m) => m['t'] == 'pong'), isTrue);
      expect(results.map((r) => r['fault']),
          ['unknownCommand', 'malformed', 'failed', null]);
      expect(local.session!.state.activeIndex, 1);
      // The state for command 4 went out before its result.
      final stateIdx = s.sent.lastIndexWhere((m) => m['t'] == 'state');
      final resultIdx =
          s.sent.indexWhere((m) => m['t'] == 'result' && m['id'] == 4);
      expect(stateIdx, lessThan(resultIdx));
    });

    test('closing tells every device', () async {
      final s = await joined();
      await host.close();
      expect(s.sent.last['t'], 'closed');
      expect(s.closed, isTrue);
    });
  });
}
