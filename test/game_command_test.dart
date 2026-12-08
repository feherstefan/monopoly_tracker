import 'dart:convert';

import 'package:carnet/domain/commands/game_command.dart';
import 'package:carnet/domain/engine/game_engine.dart';
import 'package:carnet/domain/engine/rule_error.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/game_state.dart';
import 'package:carnet/domain/models/prompt.dart';
import 'package:carnet/domain/models/trade_offer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

String dump(GameState s) => jsonEncode(s.toJson());

/// Sends [c] through JSON text and back, as the network does.
GameCommand wire(GameCommand c) =>
    GameCommand.fromJson(jsonDecode(jsonEncode(c.toJson())));

GameState ro([int players = 3]) =>
    newGame(engineWith(), mode: GameMode.romanian, players: players);

typedef Case = ({
  GameState state,
  GameCommand command,
  GameState Function(GameEngine e, GameState s) direct,
  List<int> rolls,
});

Case c(GameState state, GameCommand command,
        GameState Function(GameEngine e, GameState s) direct,
        [List<int> rolls = const []]) =>
    (state: state, command: command, direct: direct, rolls: rolls);

List<Case> cases() {
  final v = newGame(engineWith());
  final withSet = give(v, 'p0', ['parkplace', 'boardwalk']);
  final built = give(v, 'p0', ['parkplace', 'boardwalk'], houses: 1);
  final mortgaged = give(v, 'p0', ['boardwalk'], mortgaged: true);
  final jailed =
      v.updatePlayer('p0', (p) => p.copyWith(inJail: true, jailCards: 1));
  final pot = v.copyWith(pot: 150);

  // Romanian fixtures.
  final r = ro();
  final e = engineWith();
  final taxed =
      e.payRent(give(r, 'p0', ['boardwalk'], houses: 1), 'p1', 'boardwalk');
  final taxId = taxed.prompts.single.id;
  final audited = r
      .updatePlayer('p0', (p) => p.copyWith(ro: p.ro.copyWith(evadedTotal: 30)))
      .ask((id) => AuditPrompt(
          id: id,
          playerId: 'p0',
          evaded: 30,
          fine: 160,
          bribeCost: 56,
          bribeChance: 50));
  final auditId = audited.prompts.single.id;
  final dosar = give(r, 'p0', ['boardwalk']).ask((id) =>
      DosarPrompt(id: id, playerId: 'p0', propertyId: 'boardwalk', fee: 50));
  final dosarId = dosar.prompts.single.id;
  final clean = r.ask((id) => AuditCleanPrompt(id: id, playerId: 'p1'));
  final withLoan = e.romanian.takeCamatarLoan(r, 'p0', 300);
  final loanId = withLoan.loans.single.id;

  return [
    c(v, GameCommand.endTurn(), (e, s) => e.endTurn(s)),
    c(v, GameCommand.collectGo('p0'), (e, s) => e.collectGo(s, 'p0')),
    c(v, GameCommand.collectGo('p1', exact: true),
        (e, s) => e.collectGo(s, 'p1', exact: true)),
    c(v, GameCommand.transfer('p0', 'p1', 75),
        (e, s) => e.transfer(s, 'p0', 'p1', 75)),
    c(v, GameCommand.transfer(GameState.bankId, 'p2', 40),
        (e, s) => e.transfer(s, GameState.bankId, 'p2', 40)),
    c(v, GameCommand.payTax('p0', 200), (e, s) => e.payTax(s, 'p0', 200)),
    c(pot, GameCommand.claimPot('p1'), (e, s) => e.claimPot(s, 'p1')),
    c(withSet, GameCommand.payRent('p1', 'boardwalk'),
        (e, s) => e.payRent(s, 'p1', 'boardwalk')),
    c(
        give(v, 'p0', ['electriccompany']),
        GameCommand.payRent('p1', 'electriccompany', dice: 9),
        (e, s) => e.payRent(s, 'p1', 'electriccompany', dice: 9)),
    c(v, GameCommand.buyProperty('p0', 'boardwalk'),
        (e, s) => e.buyProperty(s, 'p0', 'boardwalk')),
    c(v, GameCommand.auctionSale('p2', 'boardwalk', 123),
        (e, s) => e.auctionSale(s, 'p2', 'boardwalk', 123)),
    c(withSet, GameCommand.build('p0', 'boardwalk'),
        (e, s) => e.build(s, 'p0', 'boardwalk')),
    c(built, GameCommand.sellBuilding('p0', 'boardwalk'),
        (e, s) => e.sellBuilding(s, 'p0', 'boardwalk')),
    c(withSet, GameCommand.mortgage('p0', 'boardwalk'),
        (e, s) => e.mortgage(s, 'p0', 'boardwalk')),
    c(mortgaged, GameCommand.unmortgage('p0', 'boardwalk'),
        (e, s) => e.unmortgage(s, 'p0', 'boardwalk')),
    c(
        withSet,
        GameCommand.trade(const TradeOffer(
          a: TradeSide(playerId: 'p0', cash: 10, propertyIds: ['boardwalk']),
          b: TradeSide(playerId: 'p1', cash: 300),
        )),
        (e, s) => e.trade(
            s,
            const TradeOffer(
              a: TradeSide(
                  playerId: 'p0', cash: 10, propertyIds: ['boardwalk']),
              b: TradeSide(playerId: 'p1', cash: 300),
            ))),
    c(v, GameCommand.sendToJail('p1'), (e, s) => e.sendToJail(s, 'p1')),
    c(jailed, GameCommand.leaveJail('p0'), (e, s) => e.leaveJail(s, 'p0')),
    c(jailed, GameCommand.leaveJail('p0', useCard: true),
        (e, s) => e.leaveJail(s, 'p0', useCard: true)),
    c(v, GameCommand.gainJailCard('p2'), (e, s) => e.gainJailCard(s, 'p2')),
    c(withSet, GameCommand.declareBankruptcy('p0'),
        (e, s) => e.declareBankruptcy(s, 'p0')),
    c(withSet, GameCommand.declareBankruptcy('p0', creditorId: 'p1'),
        (e, s) => e.declareBankruptcy(s, 'p0', creditorId: 'p1')),
    c(clean, GameCommand.dismissPrompt(clean.prompts.single.id),
        (e, s) => s.dismissPrompt(clean.prompts.single.id)),
    // Romanian Mode
    c(taxed, GameCommand.resolveTax(taxId, declare: true),
        (e, s) => e.romanian.resolveTax(s, taxId, declare: true)),
    c(taxed, GameCommand.resolveTax(taxId, declare: false),
        (e, s) => e.romanian.resolveTax(s, taxId, declare: false)),
    c(
        give(r, 'p0', ['parkplace', 'boardwalk']),
        GameCommand.buildFaraFactura('p0', 'boardwalk'),
        (e, s) => e.romanian.buildFaraFactura(s, 'p0', 'boardwalk'),
        [99]),
    c(audited, GameCommand.resolveAudit(auditId, bribe: false),
        (e, s) => e.romanian.resolveAudit(s, auditId, bribe: false)),
    c(audited, GameCommand.resolveAudit(auditId, bribe: true),
        (e, s) => e.romanian.resolveAudit(s, auditId, bribe: true), [10]),
    c(r, GameCommand.takeCamatarLoan('p0', 400),
        (e, s) => e.romanian.takeCamatarLoan(s, 'p0', 400)),
    c(
        r,
        GameCommand.createPlayerLoan(
            lenderId: 'p1', borrowerId: 'p0', principal: 200, ratePercent: 8),
        (e, s) => e.romanian.createPlayerLoan(s,
            lenderId: 'p1', borrowerId: 'p0', principal: 200, ratePercent: 8)),
    c(withLoan, GameCommand.repayLoan(loanId, 100),
        (e, s) => e.romanian.repayLoan(s, loanId, 100)),
    c(r, GameCommand.pickpocket('p0', 'p1'),
        (e, s) => e.romanian.pickpocket(s, 'p0', 'p1'), [10]),
    c(r, GameCommand.spin('p0', 100), (e, s) => e.romanian.spin(s, 'p0', 100),
        [60]),
    c(dosar, GameCommand.resolveDosar(dosarId, payStamp: true),
        (e, s) => e.romanian.resolveDosar(s, dosarId, payStamp: true)),
    c(dosar, GameCommand.resolveDosar(dosarId, payStamp: false),
        (e, s) => e.romanian.resolveDosar(s, dosarId, payStamp: false)),
  ];
}

void main() {
  test('every op has a round-trip + apply case', () {
    final covered = {for (final x in cases()) x.command.op};
    expect(covered, CommandOp.values.toSet());
  });

  for (final (i, x) in cases().indexed) {
    test('${x.command.op.name} #$i survives JSON and applies like the engine',
        () {
      final back = wire(x.command);
      expect(back.op, x.command.op);
      expect(jsonEncode(back.toJson()), jsonEncode(x.command.toJson()));
      final viaCommand = back.apply(engineWith(x.rolls), x.state);
      final direct = x.direct(engineWith(x.rolls), x.state);
      expect(dump(viaCommand), dump(direct));
      expect(dump(viaCommand), isNot(dump(x.state)),
          reason: 'the command should change something');
    });
  }

  test('a rule-breaking command throws its RuleException', () {
    final s = newGame(engineWith());
    expect(
        () => wire(GameCommand.buyProperty('p0', 'boardwalk'))
            .apply(engineWith(), setCash(s, 'p0', 10)),
        throwsA(isA<RuleException>()
            .having((e) => e.error, 'error', RuleError.insufficientCash)));
  });

  test('promptId is exposed only for prompt answers', () {
    expect(GameCommand.resolveTax(7, declare: true).promptId, 7);
    expect(GameCommand.dismissPrompt(3).promptId, 3);
    expect(GameCommand.endTurn().promptId, isNull);
  });

  group('fromJson refuses', () {
    test('an unknown op with a typed error', () {
      expect(
          () => GameCommand.fromJson({'op': 'teleport', 'args': {}}),
          throwsA(isA<UnknownCommandException>()
              .having((e) => e.op, 'op', 'teleport')));
    });

    test('non-objects and missing ops', () {
      expect(() => GameCommand.fromJson('endTurn'),
          throwsA(isA<CommandFormatException>()));
      expect(() => GameCommand.fromJson({'args': {}}),
          throwsA(isA<CommandFormatException>()));
      expect(() => GameCommand.fromJson({'op': 'endTurn', 'args': 4}),
          throwsA(isA<CommandFormatException>()));
    });

    test('missing or mistyped arguments', () {
      expect(
          () => GameCommand.fromJson({
                'op': 'transfer',
                'args': {'from': 'p0', 'to': 'p1'}
              }),
          throwsA(isA<CommandFormatException>()));
      expect(
          () => GameCommand.fromJson({
                'op': 'transfer',
                'args': {'from': 'p0', 'to': 'p1', 'amount': '50'}
              }),
          throwsA(isA<CommandFormatException>()));
      expect(
          () => GameCommand.fromJson({
                'op': 'resolveTax',
                'args': {'promptId': 1, 'declare': 'yes'}
              }),
          throwsA(isA<CommandFormatException>()));
    });

    test('a malformed trade offer', () {
      expect(
          () => GameCommand.fromJson({
                'op': 'trade',
                'args': {
                  'offer': {
                    'a': {
                      'playerId': 'p0',
                      'propertyIds': [1]
                    },
                    'b': {'playerId': 'p1'}
                  }
                }
              }),
          throwsA(isA<CommandFormatException>()));
    });

    test('but accepts a null creditor and ignores extra keys', () {
      final cmd = GameCommand.fromJson({
        'op': 'declareBankruptcy',
        'args': {'playerId': 'p0', 'creditorId': null, 'extra': true}
      });
      expect(cmd.args, {'playerId': 'p0', 'creditorId': null});
    });
  });

  test('TradeOffer JSON round-trips', () {
    const offer = TradeOffer(
      a: TradeSide(playerId: 'p0', cash: 5, propertyIds: ['a', 'b']),
      b: TradeSide(playerId: 'p1', jailCards: 1),
    );
    final back = TradeOffer.fromJson(
        jsonDecode(jsonEncode(offer.toJson())) as Map<String, dynamic>);
    expect(back.toJson(), offer.toJson());
  });
}
