import 'dart:convert';

import 'package:carnet/domain/commands/game_command.dart';
import 'package:carnet/domain/engine/rule_error.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/game_state.dart';
import 'package:carnet/domain/models/ledger_entry.dart';
import 'package:carnet/domain/models/loan.dart';
import 'package:carnet/domain/models/macro_event.dart';
import 'package:carnet/domain/models/player.dart';
import 'package:carnet/domain/models/prompt.dart';
import 'package:carnet/domain/models/trade_offer.dart';
import 'package:carnet/state/backends.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Matcher throwsRule(RuleError e) =>
    throwsA(isA<RuleException>().having((x) => x.error, 'error', e));

GameState ro(engine, {int players = 3}) =>
    newGame(engine, mode: GameMode.romanian, players: players);

GameState advanceTo(e, GameState s, int round) {
  while (s.round < round) {
    s = e.endTurn(s);
  }
  return s;
}

GameState withRo(
        GameState s, String id, RomanianStats Function(RomanianStats) f) =>
    s.updatePlayer(id, (p) => p.copyWith(ro: f(p.ro)));

Loan loan(String id, String lender, String borrower, int principal,
        {LoanKind kind = LoanKind.playerToPlayer, int rate = 10}) =>
    Loan(
        id: id,
        kind: kind,
        lenderId: lender,
        borrowerId: borrower,
        principal: principal,
        ratePercent: rate,
        createdRound: 1);

void main() {
  group('vanilla math and guardrails', () {
    test('net worth: cash + deeds + buildings + lent − borrowed', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['parkplace', 'boardwalk'], houses: 2);
      s = give(s, 'p0', ['balticave'], mortgaged: true);
      s = s.copyWith(loans: [
        loan('L1', 'p0', 'p1', 100),
        loan('L2', 'p2', 'p0', 250),
      ]);
      // 1500 + 350 + 400 + 4 × 200 + (60 − 33) + 100 − 250
      expect(e.economy.netWorth(s, 'p0'), 1500 + 750 + 800 + 27 + 100 - 250);
    });

    test('unmortgage interest rounds half up', () {
      final e = engineWith();
      // Baltic: mortgage 30 → 30 + 3; Mediterranean too; Oriental 50 → 55.
      expect(e.economy.unmortgageCost(classic['balticave']), 33);
      expect(e.economy.unmortgageCost(classic['orientalave']), 55);
    });

    test('refusals change nothing and say why', () {
      final e = engineWith();
      final s = give(newGame(e), 'p0', ['boardwalk', 'electriccompany']);
      final cases = <(GameState Function(), RuleError)>[
        (() => e.transfer(s, 'p0', 'p1', 0), RuleError.invalidAmount),
        (() => e.transfer(s, 'p0', 'p0', 5), RuleError.samePlayer),
        (() => e.payTax(s, 'p0', -1), RuleError.invalidAmount),
        (() => e.claimPot(s, 'p0'), RuleError.invalidAmount),
        (() => e.payRent(s, 'p0', 'boardwalk'), RuleError.samePlayer),
        (() => e.payRent(s, 'p1', 'parkplace'), RuleError.notOwner),
        (() => e.payRent(s, 'p1', 'electriccompany'), RuleError.diceRequired),
        (
          () => e.payRent(s, 'p1', 'electriccompany', dice: 13),
          RuleError.diceRequired
        ),
        (() => e.buyProperty(s, 'p1', 'boardwalk'), RuleError.alreadyOwned),
        (
          () => e.buyProperty(setCash(s, 'p1', 50), 'p1', 'parkplace'),
          RuleError.insufficientCash
        ),
        (() => e.auctionSale(s, 'p1', 'parkplace', 0), RuleError.invalidAmount),
        (() => e.build(s, 'p0', 'electriccompany'), RuleError.notStreet),
        (() => e.build(s, 'p0', 'boardwalk'), RuleError.incompleteSet),
        (() => e.build(s, 'p1', 'boardwalk'), RuleError.notOwner),
        (() => e.sellBuilding(s, 'p0', 'boardwalk'), RuleError.noBuildings),
        (() => e.unmortgage(s, 'p0', 'boardwalk'), RuleError.notMortgaged),
        (() => e.leaveJail(s, 'p0'), RuleError.notInJail),
        (
          () => e.declareBankruptcy(s, 'p0', creditorId: 'p0'),
          RuleError.samePlayer
        ),
      ];
      for (final (run, error) in cases) {
        expect(run, throwsRule(error));
      }
    });

    test('mortgaged set blocks building; uneven selling is refused', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['parkplace']);
      s = give(s, 'p0', ['boardwalk'], mortgaged: true);
      expect(() => e.build(s, 'p0', 'parkplace'),
          throwsRule(RuleError.groupMortgaged));
      var b = give(newGame(e), 'p0', ['parkplace', 'boardwalk'], houses: 1);
      b = e.build(b, 'p0', 'boardwalk');
      expect(() => e.sellBuilding(b, 'p0', 'parkplace'),
          throwsRule(RuleError.unevenBuilding));
      b = e.sellBuilding(b, 'p0', 'boardwalk');
      expect(b.player('p0').cash, 1500 - 200 + 100);
    });

    test('jail: fine 50 to the pot, card needs a card', () {
      final e = engineWith();
      var s = newGame(e, rules: const HouseRules(freeParkingPot: true));
      s = e.sendToJail(s, 'p0');
      expect(() => e.leaveJail(s, 'p0', useCard: true),
          throwsRule(RuleError.noJailCard));
      final paid = e.leaveJail(s, 'p0');
      expect(paid.player('p0').cash, 1450);
      expect(paid.pot, 50);
      expect(paid.player('p0').inJail, isFalse);
    });

    test('bankrupt players can\'t act', () {
      final e = engineWith();
      final s = e.declareBankruptcy(newGame(e), 'p1');
      expect(() => e.collectGo(s, 'p1'), throwsRule(RuleError.playerBankrupt));
      expect(() => e.declareBankruptcy(s, 'p1'),
          throwsRule(RuleError.playerBankrupt));
    });
  });

  group('trade validation', () {
    final e = engineWith();
    final base = give(newGame(e), 'p0', ['boardwalk']);
    final built = give(base, 'p0', ['parkplace', 'boardwalk'], houses: 1);

    final failures = <String, (GameState, TradeOffer, RuleError)>{
      'same player': (
        base,
        const TradeOffer(
            a: TradeSide(playerId: 'p0', cash: 1),
            b: TradeSide(playerId: 'p0')),
        RuleError.samePlayer
      ),
      'empty': (
        base,
        const TradeOffer(
            a: TradeSide(playerId: 'p0'), b: TradeSide(playerId: 'p1')),
        RuleError.tradeInvalid
      ),
      'too little cash': (
        base,
        const TradeOffer(
            a: TradeSide(playerId: 'p0', cash: 1501),
            b: TradeSide(playerId: 'p1')),
        RuleError.insufficientCash
      ),
      'negative cash': (
        base,
        const TradeOffer(
            a: TradeSide(playerId: 'p0', cash: -5),
            b: TradeSide(playerId: 'p1', cash: 5)),
        RuleError.invalidAmount
      ),
      'not their deed': (
        base,
        const TradeOffer(
            a: TradeSide(playerId: 'p1', propertyIds: ['boardwalk']),
            b: TradeSide(playerId: 'p0')),
        RuleError.notOwner
      ),
      'buildings in the group': (
        built,
        const TradeOffer(
            a: TradeSide(playerId: 'p0', propertyIds: ['parkplace']),
            b: TradeSide(playerId: 'p1', cash: 100)),
        RuleError.groupHasBuildings
      ),
      'no jail card': (
        base,
        const TradeOffer(
            a: TradeSide(playerId: 'p0', jailCards: 1),
            b: TradeSide(playerId: 'p1')),
        RuleError.noJailCard
      ),
      'bankrupt partner': (
        e.declareBankruptcy(base, 'p1'),
        const TradeOffer(
            a: TradeSide(playerId: 'p0', cash: 10),
            b: TradeSide(playerId: 'p1')),
        RuleError.playerBankrupt
      ),
    };

    for (final MapEntry(key: name, value: (s, offer, error))
        in failures.entries) {
      test('refuses: $name', () {
        expect(() => e.trade(s, offer), throwsRule(error));
      });
    }

    test('mortgaged deeds move as they are', () {
      var s = give(newGame(e), 'p0', ['balticave'], mortgaged: true);
      s = e.trade(
          s,
          const TradeOffer(
              a: TradeSide(playerId: 'p0', propertyIds: ['balticave']),
              b: TradeSide(playerId: 'p1', cash: 10)));
      expect(s.deeds['balticave']!.ownerId, 'p1');
      expect(s.deeds['balticave']!.mortgaged, isTrue);
    });
  });

  group('bankruptcy', () {
    GameState debtor(GameState s) {
      s = give(s, 'p0', ['parkplace', 'boardwalk'], houses: 2);
      s = give(s, 'p0', ['balticave']);
      s = setCash(s, 'p0', 100);
      s = s.updatePlayer('p0', (p) => p.copyWith(jailCards: 1, inJail: true));
      return s.copyWith(loans: [
        loan('Lowed', 'p1', 'p0', 300),
        loan('Lcam', GameState.bankId, 'p0', 200, kind: LoanKind.camatar),
        loan('Llent', 'p0', 'p2', 150),
        loan('Lother', 'p1', 'p2', 50),
      ]);
    }

    test('to a creditor: buildings sold at half, the rest handed over', () {
      final e = engineWith();
      var s = debtor(ro(e));
      s = e.declareBankruptcy(s, 'p0', creditorId: 'p1');
      // 4 houses × 100 back from the bank, plus 100 cash.
      expect(s.player('p1').cash, 1500 + 500);
      expect(s.player('p1').jailCards, 1);
      for (final id in ['parkplace', 'boardwalk', 'balticave']) {
        expect(s.deeds[id]!.ownerId, 'p1');
        expect(s.deeds[id]!.houses, 0);
      }
      final p0 = s.player('p0');
      expect(
          [p0.cash, p0.jailCards, p0.inJail, p0.bankrupt], [0, 0, false, true]);
      // Debts the debtor owed die; money owed to the debtor passes on.
      expect(s.loans.map((l) => '${l.id}:${l.lenderId}'),
          ['Llent:p1', 'Lother:p1']);
      final line = s.ledger.last;
      expect(line.type, LedgerType.bankruptcy);
      expect(line.amount, 500);
      expect(line.detail['buildings'], 400);
    });

    test('a loan to the creditor itself is cancelled', () {
      final e = engineWith();
      var s = ro(e).copyWith(loans: [loan('L', 'p0', 'p1', 200)]);
      s = e.declareBankruptcy(s, 'p0', creditorId: 'p1');
      expect(s.loans, isEmpty);
    });

    test('to the bank: deeds go back on sale, loans of the debtor end', () {
      final e = engineWith();
      var s = debtor(ro(e));
      s = e.declareBankruptcy(s, 'p0');
      expect(s.deeds, isEmpty);
      expect(s.loans.map((l) => l.id), ['Lother']);
      expect(s.ledger.last.toId, GameState.bankId);
      expect(s.player('p1').cash, 1500);
    });

    test('a debtor in the red hands over nothing', () {
      final e = engineWith();
      var s = setCash(newGame(e), 'p0', -300);
      s = e.declareBankruptcy(s, 'p0', creditorId: 'p2');
      expect(s.player('p2').cash, 1500);
      expect(s.ledger.last.amount, 0);
    });
  });

  group('Romanian economy guardrails', () {
    test('Romanian actions are refused in Vanilla', () {
      final e = engineWith();
      final s = newGame(e);
      expect(() => e.romanian.takeCamatarLoan(s, 'p0', 100),
          throwsRule(RuleError.notRomanian));
      expect(() => e.romanian.spin(s, 'p0', 10),
          throwsRule(RuleError.notRomanian));
      expect(() => e.romanian.pickpocket(s, 'p0', 'p1'),
          throwsRule(RuleError.notRomanian));
      expect(() => e.romanian.buildFaraFactura(s, 'p0', 'boardwalk'),
          throwsRule(RuleError.notRomanian));
    });

    test('no gambling on a cămătar loan or under 100 cash', () {
      final e = engineWith([0]);
      var s = e.romanian.takeCamatarLoan(ro(e), 'p0', 200);
      expect(() => e.romanian.spin(s, 'p0', 50),
          throwsRule(RuleError.gamblingWithLoan));
      final poor = setCash(ro(e), 'p1', 99);
      expect(() => e.romanian.spin(poor, 'p1', 10),
          throwsRule(RuleError.gamblingTooPoor));
      // A player loan isn't a cămătar: spinning is allowed.
      s = e.romanian.createPlayerLoan(ro(e),
          lenderId: 'p1', borrowerId: 'p2', principal: 100, ratePercent: 5);
      expect(e.romanian.slotBlock(s, 'p2'), isNull);
      expect(() => e.romanian.spin(s, 'p2', 201),
          throwsRule(RuleError.betTooHigh));
      expect(() => e.romanian.spin(s, 'p2', 0),
          throwsRule(RuleError.invalidAmount));
    });

    test('one cămătar loan at a time, within the cap, for live players', () {
      final e = engineWith();
      var s = e.romanian.takeCamatarLoan(ro(e), 'p0', 500);
      expect(() => e.romanian.takeCamatarLoan(s, 'p0', 1),
          throwsRule(RuleError.loanAlreadyActive));
      expect(() => e.romanian.takeCamatarLoan(s, 'p1', 501),
          throwsRule(RuleError.loanOverCap));
      expect(() => e.romanian.takeCamatarLoan(s, 'p1', 0),
          throwsRule(RuleError.invalidAmount));
      final gone = e.declareBankruptcy(s, 'p2');
      expect(() => e.romanian.takeCamatarLoan(gone, 'p2', 100),
          throwsRule(RuleError.playerBankrupt));
      // Net worth at or below zero: no cap at all after round 5.
      final broke = setCash(ro(e).copyWith(round: 6), 'p1', -10);
      expect(e.romanian.camatarCap(broke, 'p1'), 0);
    });

    test('player loans: lender needs the cash, terms must be sane', () {
      final e = engineWith();
      final s = setCash(ro(e), 'p1', 50);
      expect(
          () => e.romanian.createPlayerLoan(s,
              lenderId: 'p1', borrowerId: 'p0', principal: 51, ratePercent: 5),
          throwsRule(RuleError.insufficientCash));
      expect(
          () => e.romanian.createPlayerLoan(s,
              lenderId: 'p0', borrowerId: 'p0', principal: 5, ratePercent: 5),
          throwsRule(RuleError.samePlayer));
      expect(
          () => e.romanian.createPlayerLoan(s,
              lenderId: 'p0', borrowerId: 'p1', principal: 5, ratePercent: -1),
          throwsRule(RuleError.invalidAmount));
    });

    test('repaying more than owed or more than you have is refused', () {
      final e = engineWith();
      var s = e.romanian.takeCamatarLoan(ro(e), 'p0', 300);
      final id = s.loans.single.id;
      expect(() => e.romanian.repayLoan(s, id, 301),
          throwsRule(RuleError.invalidAmount));
      s = setCash(s, 'p0', 20);
      expect(() => e.romanian.repayLoan(s, id, 100),
          throwsRule(RuleError.insufficientCash));
    });
  });

  group('loan compounding', () {
    test('a player loan compounds on every miss and never seizes', () {
      final e = engineWith();
      var s = e.romanian.createPlayerLoan(ro(e),
          lenderId: 'p1', borrowerId: 'p0', principal: 200, ratePercent: 10);
      s = give(setCash(s, 'p0', 0), 'p0', ['balticave']);
      s = advanceTo(e, s, 2);
      expect(s.loans.single.principal, 220);
      expect(s.loans.single.missedPayments, 1);
      s = advanceTo(e, s, 3);
      expect(s.loans.single.principal, 242);
      expect(s.loans.single.missedPayments, 2);
      expect(s.deeds['balticave']!.ownerId, 'p0');
      expect(s.player('p1').cash, 1300, reason: 'no interest collected');
      expect(s.ledger.last.type, LedgerType.loanMissed);
    });

    test('cămătar: miss compounds, 2nd seizes, counter resets, repeats', () {
      // Audits after rounds 3 and 6 draw p0 (clean); the macro draws inflation.
      final e = engineWith([0, 0, 0]);
      var s = e.romanian.takeCamatarLoan(ro(e), 'p0', 400);
      s = give(s, 'p0', ['boardwalk', 'balticave']);
      s = give(s, 'p0', ['mediterraneanave'], mortgaged: true);
      s = setCash(s, 'p0', 10);
      Loan camatar() => s.camatarLoanOf('p0')!;

      s = advanceTo(e, s, 2); // 15% of 400 = 60 missed
      expect([camatar().principal, camatar().missedPayments], [460, 1]);
      s = advanceTo(e, s, 3); // 2nd miss: cheapest unmortgaged goes
      expect(s.deeds.containsKey('balticave'), isFalse);
      expect([camatar().principal, camatar().missedPayments], [460, 0]);
      s = advanceTo(e, s, 4); // 69 missed
      expect([camatar().principal, camatar().missedPayments], [529, 1]);
      s = advanceTo(e, s, 5);
      expect(s.deeds.containsKey('boardwalk'), isFalse);
      expect(camatar().missedPayments, 0);
      s = advanceTo(e, s, 6); // 79 missed
      expect([camatar().principal, camatar().missedPayments], [608, 1]);
      s = advanceTo(e, s, 7); // only a mortgaged deed left: compounds
      expect([camatar().principal, camatar().missedPayments], [699, 2]);
      expect(s.deeds['mediterraneanave']!.ownerId, 'p0');
      expect(s.player('p0').cash, 10);
    });

    test('interest paid when the cash is there resets nothing', () {
      final e = engineWith();
      var s = e.romanian.createPlayerLoan(ro(e),
          lenderId: 'p1', borrowerId: 'p0', principal: 100, ratePercent: 0);
      s = advanceTo(e, s, 2);
      expect(s.ledger.where((l) => l.type == LedgerType.loanInterest), isEmpty,
          reason: 'a 0% loan charges nothing');
    });
  });

  group('ANAF', () {
    test('the audit roll is weighted exactly by risk', () {
      var s = ro(engineWith());
      s = withRo(s, 'p1', (r) => r.copyWith(auditRisk: 50));
      s = withRo(s, 'p2', (r) => r.copyWith(auditRisk: 25));
      final counts = <String, int>{};
      for (var roll = 0; roll < 80; roll++) {
        final id = engineWith([roll]).romanian.pickAuditTarget(s);
        counts[id] = (counts[id] ?? 0) + 1;
      }
      expect(counts, {'p0': 5, 'p1': 50, 'p2': 25});
    });

    test('bankrupt players are never audited', () {
      final e = engineWith();
      var s = withRo(ro(e), 'p1', (r) => r.copyWith(auditRisk: 70));
      s = e.declareBankruptcy(s, 'p1');
      final counts = <String, int>{};
      for (var roll = 0; roll < 10; roll++) {
        final id = engineWith([roll]).romanian.pickAuditTarget(s);
        counts[id] = (counts[id] ?? 0) + 1;
      }
      expect(counts, {'p0': 5, 'p2': 5});
    });

    test('evading raises risk by 10 per decision and caps at 80', () {
      final e = engineWith();
      var s = give(ro(e), 'p0', ['boardwalk'], houses: 1);
      for (var i = 0; i < 9; i++) {
        s = e.payRent(s, 'p1', 'boardwalk');
        s = e.romanian.resolveTax(s, s.prompts.single.id, declare: false);
      }
      expect(s.player('p0').ro.auditRisk, 80);
      expect(s.player('p0').ro.evadedTotal, 9 * 30);
    });

    test('audit fine and tax are 20% higher in Inflation', () {
      final e = engineWith();
      var s = ro(e).copyWith(
          macro: const MacroEvent(
              type: MacroEventType.inflation, startRound: 1, endRound: 2));
      expect(e.romanian.auditFine(s, 100), 360);
      s = give(s, 'p0', ['boardwalk'], houses: 1);
      s = e.payRent(s, 'p1', 'boardwalk');
      expect((s.prompts.single as TaxPrompt).tax, 36);
    });

    test('a resolved prompt can\'t be answered twice', () {
      final e = engineWith();
      var s = give(ro(e), 'p0', ['boardwalk']);
      s = e.payRent(s, 'p1', 'boardwalk');
      final id = s.prompts.single.id;
      s = e.romanian.resolveTax(s, id, declare: true);
      expect(() => e.romanian.resolveTax(s, id, declare: true),
          throwsRule(RuleError.promptMissing));
    });

    test('a bribe needs its cost in cash', () {
      final e = engineWith();
      var s = setCash(ro(e), 'p0', 10).ask((id) => AuditPrompt(
          id: id,
          playerId: 'p0',
          evaded: 50,
          fine: 200,
          bribeCost: 70,
          bribeChance: 50));
      expect(() => e.romanian.resolveAudit(s, s.prompts.single.id, bribe: true),
          throwsRule(RuleError.insufficientCash));
      s = e.romanian.resolveAudit(s, s.prompts.single.id, bribe: false);
      expect(s.player('p0').cash, -190, reason: 'forced fine may go negative');
    });
  });

  group('dosar cu șină', () {
    test('a hotel can open a dosar; Vanilla never does', () {
      final e = engineWith([14]);
      var s = give(ro(e), 'p0', ['parkplace', 'boardwalk'], houses: 4);
      s = e.build(s, 'p0', 'boardwalk');
      expect(s.deeds['boardwalk']!.hasHotel, isTrue);
      expect(s.prompts.single, isA<DosarPrompt>());
      final v = engineWith();
      final vs = e.build(
          give(newGame(v), 'p0', ['parkplace', 'boardwalk'], houses: 4),
          'p0',
          'boardwalk');
      expect(vs.prompts, isEmpty);
    });

    test('auctions open dosars too', () {
      final e = engineWith([0]);
      final s = e.auctionSale(ro(e), 'p1', 'boardwalk', 100);
      expect((s.prompts.single as DosarPrompt).playerId, 'p1');
    });

    test('the stamp costs 60 in Inflation and goes to the pot', () {
      final e = engineWith([0]);
      var s = newGame(e,
              mode: GameMode.romanian,
              rules: const HouseRules(freeParkingPot: true))
          .copyWith(
              macro: const MacroEvent(
                  type: MacroEventType.inflation, startRound: 1, endRound: 2));
      s = e.buyProperty(s, 'p0', 'balticave');
      final d = s.prompts.single as DosarPrompt;
      expect(d.fee, 60);
      s = e.romanian.resolveDosar(s, d.id, payStamp: true);
      expect(s.pot, 60);
      expect(s.player('p0').cash, 1500 - 60 - 60);
      expect(s.deeds['balticave']!.rentBlockedThroughRound, isNull);
    });

    test('a waiting deed charges no rent, then resumes', () {
      final e = engineWith([0]);
      var s = e.buyProperty(ro(e), 'p0', 'boardwalk');
      s = e.romanian.resolveDosar(s, s.prompts.single.id, payStamp: false);
      final blocked = e.payRent(s, 'p1', 'boardwalk');
      expect(blocked.ledger.last.amount, 0);
      expect(blocked.ledger.last.detail['rule'], 'dosarBlocked');
      expect(blocked.prompts, isEmpty, reason: 'no rent, no tax');
    });
  });

  group('macro events', () {
    GameState toRound7(List<int> rolls) {
      final e = engineWith(rolls);
      return advanceTo(e, ro(e), 7);
    }

    test('the roll picks inflation, rate hike or Black Friday', () {
      expect(toRound7([0, 0, 0]).macro!.type, MacroEventType.inflation);
      expect(toRound7([0, 0, 1]).macro!.type, MacroEventType.rateHike);
      expect(toRound7([0, 0, 2]).macro!.type, MacroEventType.blackFriday);
    });

    test('each start raises a table notice for the active player', () {
      final s = toRound7([0, 0, 1]);
      final notice = s.prompts.whereType<MacroPrompt>().single;
      expect(notice.playerId, s.activePlayer.id);
      expect(s.ledger.any((l) => l.type == LedgerType.macroStarted), isTrue);
    });

    test('inflation: GO, taxes and the jail fine +20%, then it ends', () {
      final e = engineWith();
      var s = ro(e).copyWith(
          macro: const MacroEvent(
              type: MacroEventType.inflation, startRound: 1, endRound: 2));
      expect(e.collectGo(s, 'p0').player('p0').cash, 1740);
      expect(e.payTax(s, 'p0', 100).player('p0').cash, 1380);
      s = e.sendToJail(s, 'p0');
      expect(e.leaveJail(s, 'p0').player('p0').cash, 1440);
      final later = s.copyWith(round: 3);
      expect(e.collectGo(later, 'p1').player('p1').cash, 1700);
      // Vanilla ignores macro events even if one is set.
      final v = newGame(e).copyWith(macro: s.macro);
      expect(e.collectGo(v, 'p0').player('p0').cash, 1700);
    });

    test('rate hike doubles player-loan interest too', () {
      final e = engineWith();
      var s = e.romanian.createPlayerLoan(ro(e),
          lenderId: 'p1', borrowerId: 'p0', principal: 100, ratePercent: 10);
      s = s.copyWith(
          macro: const MacroEvent(
              type: MacroEventType.rateHike, startRound: 2, endRound: 3));
      s = advanceTo(e, s, 2);
      expect(s.player('p1').cash, 1400 + 20);
    });

    test('Black Friday skips auctions and expires after its window', () {
      final e = engineWith([99, 99]);
      final s = ro(e).copyWith(
          macro: const MacroEvent(
              type: MacroEventType.blackFriday, startRound: 1, endRound: 2));
      final auctioned = e.auctionSale(s, 'p0', 'boardwalk', 100);
      expect(auctioned.player('p0').cash, 1400);
      expect(auctioned.macro!.consumed, isFalse);
      final late = e.buyProperty(s.copyWith(round: 3), 'p1', 'parkplace');
      expect(late.player('p1').cash, 1500 - 350);
      expect(e.economy.purchasePrice(s, 'parkplace'), 298);
    });
  });

  group('undo', () {
    test('restores a resolved prompt and the hidden state with it', () async {
      final e = engineWith();
      var s = give(ro(e), 'p0', ['boardwalk'], houses: 1);
      final backend = LocalBackend(engine: e, session: GameSession(state: s));
      await backend.submit(GameCommand.payRent('p1', 'boardwalk'));
      final prompt = backend.session!.state.prompts.single;
      await backend.submit(GameCommand.resolveTax(prompt.id, declare: false));
      expect(backend.session!.state.prompts, isEmpty);
      expect(backend.session!.state.player('p0').ro.auditRisk, 15);

      backend.undo();
      expect(backend.session!.state.prompts.single.id, prompt.id);
      expect(backend.session!.state.player('p0').ro.auditRisk, 5);
      expect(backend.session!.struck.single.type, LedgerType.taxEvaded);

      backend.undo();
      expect(backend.session!.state.prompts, isEmpty);
      expect(backend.session!.state.player('p1').cash, 1500);
      expect(backend.session!.canUndo, isFalse);
      backend.undo(); // nothing left: no-op
      expect(
          jsonEncode(backend.session!.state.toJson()), jsonEncode(s.toJson()));
    });

    test('a refused command leaves no undo step', () async {
      final e = engineWith();
      final backend =
          LocalBackend(engine: e, session: GameSession(state: newGame(e)));
      final out = await backend.submit(GameCommand.claimPot('p0'));
      expect(out.error, RuleError.invalidAmount);
      expect(backend.session!.canUndo, isFalse);
    });
  });
}
