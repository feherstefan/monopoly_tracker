import 'package:flutter_test/flutter_test.dart';
import 'package:monopoly_game/domain/engine/rule_error.dart';
import 'package:monopoly_game/domain/models/game_settings.dart';
import 'package:monopoly_game/domain/models/game_state.dart';
import 'package:monopoly_game/domain/models/ledger_entry.dart';
import 'package:monopoly_game/domain/models/trade_offer.dart';

import 'helpers.dart';

Matcher throwsRule(RuleError e) =>
    throwsA(isA<RuleException>().having((x) => x.error, 'error', e));

void main() {
  test('new game: 1,500 each, GO pays 200', () {
    final e = engineWith();
    var s = newGame(e);
    expect(s.players.map((p) => p.cash), [1500, 1500, 1500]);
    s = e.collectGo(s, 'p0');
    expect(s.player('p0').cash, 1700);
  });

  test('double GO on exact landing only with the house rule', () {
    final e = engineWith();
    var s = newGame(e);
    expect(e.collectGo(s, 'p0', exact: true).player('p0').cash, 1700);
    s = newGame(e, rules: const HouseRules(doubleGoOnExact: true));
    expect(e.collectGo(s, 'p0', exact: true).player('p0').cash, 1900);
  });

  group('rent', () {
    test('base, 2x full set, houses, hotel', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['kentuckyave']);
      expect(e.economy.rent(s, 'kentuckyave').amount, 18);
      s = give(s, 'p0', ['indianaave', 'illinoisave']);
      expect(e.economy.rent(s, 'kentuckyave').amount, 36);
      s = give(s, 'p0', ['kentuckyave'], houses: 3);
      expect(e.economy.rent(s, 'kentuckyave').amount, 700);
      s = give(s, 'p0', ['kentuckyave'], houses: 5);
      expect(e.economy.rent(s, 'kentuckyave').amount, 1050);
    });

    test('railroads 25/50/100/200', () {
      final e = engineWith();
      final rr = [
        'readingrailroad',
        'pennsylvaniarailroad',
        'borailroad',
        'shortlinerailroad'
      ];
      var s = newGame(e);
      for (var i = 0; i < 4; i++) {
        s = give(s, 'p0', [rr[i]]);
        expect(e.economy.rent(s, rr[0]).amount, [25, 50, 100, 200][i]);
      }
    });

    test('utilities 4x / 10x dice', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['electriccompany']);
      expect(e.economy.rent(s, 'electriccompany', dice: 7).amount, 28);
      s = give(s, 'p0', ['waterworks']);
      expect(e.economy.rent(s, 'electriccompany', dice: 7).amount, 70);
    });

    test('mortgaged deed collects nothing; jailed owner with house rule', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['boardwalk'], mortgaged: true);
      expect(e.economy.rent(s, 'boardwalk').amount, 0);
      s = give(newGame(e, rules: const HouseRules(noRentInJail: true)), 'p0',
          ['boardwalk']);
      s = e.sendToJail(s, 'p0');
      expect(e.economy.rent(s, 'boardwalk').amount, 0);
    });

    test('payRent moves cash and may push the payer negative', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['boardwalk'], houses: 5);
      s = setCash(s, 'p1', 100);
      s = e.payRent(s, 'p1', 'boardwalk');
      expect(s.player('p1').cash, -1900);
      expect(s.player('p0').cash, 3500);
      expect(s.ledger.last.type, LedgerType.rent);
    });
  });

  group('mortgage', () {
    test('mortgage pays half, unmortgage costs value + 10%', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['boardwalk']);
      s = e.mortgage(s, 'p0', 'boardwalk');
      expect(s.player('p0').cash, 1700);
      s = e.unmortgage(s, 'p0', 'boardwalk');
      expect(s.player('p0').cash, 1700 - 220);
    });

    test('cannot mortgage while the group has buildings', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['parkplace', 'boardwalk'], houses: 1);
      expect(() => e.mortgage(s, 'p0', 'boardwalk'),
          throwsRule(RuleError.groupHasBuildings));
    });
  });

  group('building', () {
    test('needs full set and builds evenly', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['parkplace']);
      expect(() => e.build(s, 'p0', 'parkplace'),
          throwsRule(RuleError.incompleteSet));
      s = give(s, 'p0', ['boardwalk']);
      s = e.build(s, 'p0', 'parkplace');
      expect(() => e.build(s, 'p0', 'parkplace'),
          throwsRule(RuleError.unevenBuilding));
      s = e.build(s, 'p0', 'boardwalk');
      expect(s.player('p0').cash, 1100);
    });

    test('fifth building is a hotel, then no more', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['parkplace', 'boardwalk'], houses: 4);
      s = e.build(s, 'p0', 'boardwalk');
      expect(s.deeds['boardwalk']!.hasHotel, isTrue);
      expect(s.ledger.last.type, LedgerType.buildHotel);
    });
  });

  test('atomic trade swaps cash, deeds and jail cards', () {
    final e = engineWith();
    var s = give(newGame(e), 'p0', ['boardwalk']);
    s = give(s, 'p1', ['parkplace']);
    s = e.gainJailCard(s, 'p1');
    s = e.trade(
        s,
        const TradeOffer(
          a: TradeSide(playerId: 'p0', cash: 100, propertyIds: ['boardwalk']),
          b: TradeSide(
              playerId: 'p1', propertyIds: ['parkplace'], jailCards: 1),
        ));
    expect(s.deeds['boardwalk']!.ownerId, 'p1');
    expect(s.deeds['parkplace']!.ownerId, 'p0');
    expect(s.player('p0').cash, 1400);
    expect(s.player('p1').cash, 1600);
    expect(s.player('p0').jailCards, 1);
  });

  test('a failing trade changes nothing', () {
    final e = engineWith();
    final s = give(newGame(e), 'p0', ['boardwalk']);
    expect(
        () => e.trade(
            s,
            const TradeOffer(
              a: TradeSide(playerId: 'p0', propertyIds: ['boardwalk']),
              b: TradeSide(playerId: 'p1', cash: 9999),
            )),
        throwsRule(RuleError.insufficientCash));
  });

  test('free parking pot collects taxes and pays out', () {
    final e = engineWith();
    var s = newGame(e, rules: const HouseRules(freeParkingPot: true));
    s = e.payTax(s, 'p0', 200);
    s = e.payTax(s, 'p1', 100);
    expect(s.pot, 300);
    s = e.claimPot(s, 'p2');
    expect(s.pot, 0);
    expect(s.player('p2').cash, 1800);
  });

  test('bankruptcy to a creditor hands over cash, deeds, cards', () {
    final e = engineWith();
    var s = give(newGame(e), 'p0', ['parkplace', 'boardwalk'], houses: 2);
    s = setCash(s, 'p0', 50);
    s = e.gainJailCard(s, 'p0');
    s = e.declareBankruptcy(s, 'p0', creditorId: 'p1');
    // 4 houses sold at 100 each.
    expect(s.player('p1').cash, 1500 + 50 + 400);
    expect(s.deeds['boardwalk']!.ownerId, 'p1');
    expect(s.deeds['boardwalk']!.houses, 0);
    expect(s.player('p1').jailCards, 1);
    expect(s.player('p0').bankrupt, isTrue);
  });

  test('bankruptcy to the bank returns deeds to the bank', () {
    final e = engineWith();
    var s = give(newGame(e), 'p0', ['boardwalk'], mortgaged: true);
    s = e.declareBankruptcy(s, 'p0');
    expect(s.deeds.containsKey('boardwalk'), isFalse);
  });

  test('turns skip bankrupt players and advance rounds', () {
    final e = engineWith();
    var s = newGame(e);
    s = e.declareBankruptcy(s, 'p1');
    s = e.endTurn(s);
    expect(s.activePlayer.id, 'p2');
    s = e.endTurn(s);
    expect(s.activePlayer.id, 'p0');
    expect(s.round, 2);
  });

  test('state round-trips through JSON', () {
    final e = engineWith();
    var s = give(newGame(e, mode: GameMode.romanian), 'p0', ['boardwalk']);
    s = e.payRent(s, 'p1', 'boardwalk');
    final back = GameState.fromJson(s.toJson());
    expect(back.toJson(), s.toJson());
  });
}
