import 'package:flutter_test/flutter_test.dart';
import 'package:monopoly_game/domain/engine/romanian_rules.dart';
import 'package:monopoly_game/domain/engine/rule_error.dart';
import 'package:monopoly_game/domain/models/game_settings.dart';
import 'package:monopoly_game/domain/models/game_state.dart';
import 'package:monopoly_game/domain/models/ledger_entry.dart';
import 'package:monopoly_game/domain/models/macro_event.dart';
import 'package:monopoly_game/domain/models/prompt.dart';

import 'helpers.dart';

Matcher throwsRule(RuleError e) =>
    throwsA(isA<RuleException>().having((x) => x.error, 'error', e));

GameState ro(engine, {int players = 3}) =>
    newGame(engine, mode: GameMode.romanian, players: players);

/// Ends turns until the round counter reaches [round].
GameState advanceTo(e, GameState s, int round) {
  while (s.round < round) {
    s = e.endTurn(s);
  }
  return s;
}

void main() {
  group('A. income tax', () {
    test('rent raises a 15% tax prompt for the landlord', () {
      final e = engineWith();
      var s = give(ro(e), 'p0', ['boardwalk'], houses: 1); // rent 200
      s = e.payRent(s, 'p1', 'boardwalk');
      final p = s.prompts.single as TaxPrompt;
      expect(p.playerId, 'p0');
      expect(p.tax, 30);
    });

    test('declare pays 15%; evade adds to evadedTotal and +10 risk', () {
      final e = engineWith();
      var s = give(ro(e), 'p0', ['boardwalk'], houses: 1);
      s = e.payRent(s, 'p1', 'boardwalk');
      final id = s.prompts.single.id;
      final declared = e.romanian.resolveTax(s, id, declare: true);
      expect(declared.player('p0').cash, 1500 + 200 - 30);
      final evaded = e.romanian.resolveTax(s, id, declare: false);
      expect(evaded.player('p0').cash, 1700);
      expect(evaded.player('p0').ro.evadedTotal, 30);
      expect(evaded.player('p0').ro.auditRisk, 15);
      expect(evaded.prompts, isEmpty);
    });

    test('vanilla rent raises no prompt', () {
      final e = engineWith();
      var s = give(newGame(e), 'p0', ['boardwalk']);
      s = e.payRent(s, 'p1', 'boardwalk');
      expect(s.prompts, isEmpty);
    });
  });

  test('Fără Factură: 25% off, saving evaded, +15 risk', () {
    final e = engineWith();
    var s = give(ro(e), 'p0', ['parkplace', 'boardwalk']);
    s = e.romanian.buildFaraFactura(s, 'p0', 'boardwalk');
    expect(s.player('p0').cash, 1500 - 150);
    expect(s.player('p0').ro.evadedTotal, 50);
    expect(s.player('p0').ro.auditRisk, 20);
  });

  test('audit risk caps at 80%', () {
    final e = engineWith();
    var s = give(ro(e), 'p0', ['parkplace', 'boardwalk']);
    for (var i = 0; i < 4; i++) {
      s = e.romanian.buildFaraFactura(s, 'p0', 'parkplace');
      s = e.romanian.buildFaraFactura(s, 'p0', 'boardwalk');
    }
    expect(s.player('p0').ro.auditRisk, RomanianStats80);
  });

  group('ANAF', () {
    test('weighted roll picks by audit risk', () {
      // risks: p0=5, p1=50, p2=5 → total 60. Roll 5..54 hits p1.
      var s = ro(engineWith());
      s = s.updatePlayer(
          'p1', (p) => p.copyWith(ro: p.ro.copyWith(auditRisk: 50)));
      expect(engineWith([4]).romanian.pickAuditTarget(s), 'p0');
      expect(engineWith([5]).romanian.pickAuditTarget(s), 'p1');
      expect(engineWith([54]).romanian.pickAuditTarget(s), 'p1');
      expect(engineWith([55]).romanian.pickAuditTarget(s), 'p2');
    });

    test('runs after round 3; clean player resets risk to 5', () {
      final e = engineWith([0]); // picks p0
      var s = ro(e);
      s = s.updatePlayer(
          'p0', (p) => p.copyWith(ro: p.ro.copyWith(auditRisk: 40)));
      s = advanceTo(e, s, 4);
      expect(s.prompts.single, isA<AuditCleanPrompt>());
      expect(s.player('p0').ro.auditRisk, 5);
    });

    test('fine = evaded × 2 + 100; paying wipes the slate', () {
      final e = engineWith([0]);
      var s = ro(e);
      s = s.updatePlayer(
          'p0',
          (p) =>
              p.copyWith(ro: p.ro.copyWith(evadedTotal: 200, auditRisk: 45)));
      s = advanceTo(e, s, 4);
      final a = s.prompts.single as AuditPrompt;
      expect(a.fine, 500);
      expect(a.bribeCost, 175);
      expect(a.bribeChance, 50);
      s = e.romanian.resolveAudit(s, a.id, bribe: false);
      expect(s.player('p0').cash, 1000);
      expect(s.player('p0').ro.evadedTotal, 0);
      expect(s.player('p0').ro.auditRisk, 5);
    });

    test('Șpagă success waives the fine; failure costs both and jails', () {
      GameState setup(List<int> rolls) {
        final e = engineWith(rolls);
        var s = ro(e);
        s = s.updatePlayer(
            'p0',
            (p) =>
                p.copyWith(ro: p.ro.copyWith(evadedTotal: 200, auditRisk: 45)));
        s = advanceTo(e, s, 4);
        return e.romanian.resolveAudit(s, s.prompts.single.id, bribe: true);
      }

      final win = setup([0, 49]);
      expect(win.player('p0').cash, 1500 - 175);
      expect(win.player('p0').ro.successfulBribes, 1);
      expect(win.ledger.last.type, isNot(LedgerType.bribeFailed));

      final lose = setup([0, 50]);
      expect(lose.player('p0').cash, 1500 - 175 - 500);
      expect(lose.player('p0').inJail, isTrue);
      expect(lose.player('p0').ro.evadedTotal, 0);
    });

    test('bribe chance: max(10, 50 − 10 × successes)', () {
      expect([0, 1, 2, 3, 4, 5, 9].map(RomanianRules.bribeChance),
          [50, 40, 30, 20, 10, 10, 10]);
    });
  });

  group('B. cămătari', () {
    test('cap is 500 in rounds 1–5, then 50% of net worth', () {
      final e = engineWith();
      var s = ro(e);
      expect(e.romanian.camatarCap(s, 'p0'), 500);
      s = s.copyWith(round: 6);
      expect(e.romanian.camatarCap(s, 'p0'), 750);
      expect(() => e.romanian.takeCamatarLoan(s, 'p0', 751),
          throwsRule(RuleError.loanOverCap));
    });

    test('one active loan; 15% interest at the start of your turn', () {
      final e = engineWith();
      var s = ro(e);
      s = e.romanian.takeCamatarLoan(s, 'p0', 400);
      expect(() => e.romanian.takeCamatarLoan(s, 'p0', 50),
          throwsRule(RuleError.loanAlreadyActive));
      s = advanceTo(e, s, 2); // back to p0
      expect(s.player('p0').cash, 1900 - 60);
    });

    test('1st miss compounds, 2nd miss seizes the cheapest unmortgaged deed',
        () {
      final e = engineWith();
      var s = ro(e);
      s = e.romanian.takeCamatarLoan(s, 'p0', 400);
      s = give(s, 'p0', ['boardwalk', 'balticave']);
      s = give(s, 'p0', ['mediterraneanave'], mortgaged: true);
      s = setCash(s, 'p0', 10);
      s = advanceTo(e, s, 2);
      expect(s.camatarLoanOf('p0')!.principal, 460);
      s = advanceTo(e, s, 3);
      expect(s.deeds.containsKey('balticave'), isFalse);
      expect(s.deeds['mediterraneanave']!.ownerId, 'p0');
      expect(s.ledger.last.type, LedgerType.loanSeizure);
    });

    test('repaying in full frees you to borrow again', () {
      final e = engineWith();
      var s = ro(e);
      s = e.romanian.takeCamatarLoan(s, 'p0', 300);
      final id = s.camatarLoanOf('p0')!.id;
      s = e.romanian.repayLoan(s, id, 100);
      expect(s.camatarLoanOf('p0')!.principal, 200);
      s = e.romanian.repayLoan(s, id, 200);
      expect(s.camatarLoanOf('p0'), isNull);
      s = e.romanian.takeCamatarLoan(s, 'p0', 100);
    });

    test('player loan pays the agreed rate to the lender', () {
      final e = engineWith();
      var s = ro(e);
      s = e.romanian.createPlayerLoan(s,
          lenderId: 'p1', borrowerId: 'p0', principal: 300, ratePercent: 10);
      s = advanceTo(e, s, 2);
      expect(s.player('p0').cash, 1800 - 30);
      expect(s.player('p1').cash, 1200 + 30);
    });

    test('Rate Hike doubles loan interest', () {
      final e = engineWith();
      var s = ro(e);
      s = e.romanian.takeCamatarLoan(s, 'p0', 400);
      s = s.copyWith(
          macro: const MacroEvent(
              type: MacroEventType.rateHike, startRound: 2, endRound: 3));
      s = advanceTo(e, s, 2);
      expect(s.player('p0').cash, 1900 - 120);
    });
  });

  group('C. ciordeală', () {
    test('success steals 12% of cash, capped at 250', () {
      final e = engineWith([44]);
      var s = ro(e);
      s = e.romanian.pickpocket(s, 'p0', 'p1');
      expect(s.player('p0').cash, 1500 + 180);
      final e2 = engineWith([0]);
      var s2 = setCash(ro(e2), 'p1', 5000);
      s2 = e2.romanian.pickpocket(s2, 'p0', 'p1');
      expect(s2.player('p0').cash, 1750);
    });

    test('failure pays the victim max(100, 10% of thief cash)', () {
      final e = engineWith([45]);
      var s = ro(e);
      s = e.romanian.pickpocket(s, 'p0', 'p1');
      expect(s.player('p0').cash, 1350);
      expect(s.player('p1').cash, 1650);
      final e2 = engineWith([99]);
      var s2 = setCash(ro(e2), 'p0', 500);
      s2 = e2.romanian.pickpocket(s2, 'p0', 'p1');
      expect(s2.player('p0').cash, 400);
    });

    test('4-round thief cooldown and 2-round victim shield', () {
      final e = engineWith([99, 99, 99]);
      var s = ro(e);
      s = e.romanian.pickpocket(s, 'p0', 'p1');
      expect(() => e.romanian.pickpocket(s, 'p0', 'p2'),
          throwsRule(RuleError.thiefCooldown));
      expect(() => e.romanian.pickpocket(s, 'p2', 'p1'),
          throwsRule(RuleError.victimShielded));
      s = s.copyWith(round: 3);
      s = e.romanian.pickpocket(s, 'p2', 'p1');
      s = s.copyWith(round: 5);
      s = e.romanian.pickpocket(s, 'p0', 'p2');
    });
  });

  group('D. păcănele', () {
    test('max bet = min(200, 25% cash)', () {
      final e = engineWith();
      var s = ro(e);
      expect(e.romanian.maxBet(s, 'p0'), 200);
      s = setCash(s, 'p0', 400);
      expect(e.romanian.maxBet(s, 'p0'), 100);
    });

    test('odds 57 lose / 40 win 2x / 3 jackpot 4x', () {
      int after(int roll) {
        final e = engineWith([roll]);
        return e.romanian.spin(ro(e), 'p0', 100).player('p0').cash;
      }

      expect(after(0), 1400);
      expect(after(56), 1400);
      expect(after(57), 1600);
      expect(after(96), 1600);
      expect(after(97), 1800);
      expect(after(99), 1800);
    });

    test('guardrails: one spin per turn, no loan, at least 100 cash', () {
      final e = engineWith([0, 0]);
      var s = ro(e);
      s = e.romanian.spin(s, 'p0', 50);
      expect(() => e.romanian.spin(s, 'p0', 50),
          throwsRule(RuleError.alreadySpun));
      s = setCash(ro(e), 'p1', 99);
      expect(e.romanian.slotBlock(s, 'p1'), RuleError.gamblingTooPoor);
      s = e.romanian.takeCamatarLoan(ro(e), 'p2', 100);
      expect(e.romanian.slotBlock(s, 'p2'), RuleError.gamblingWithLoan);
    });

    test('spin flag resets at the start of your next turn', () {
      final e = engineWith([0]);
      var s = e.romanian.spin(ro(e), 'p0', 50);
      s = advanceTo(e, s, 2);
      expect(s.player('p0').ro.spunThisTurn, isFalse);
    });
  });

  group('E. dosar and macro', () {
    test('15% chance on purchase; waiting blocks rent through next round', () {
      final e = engineWith([14]);
      var s = ro(e);
      s = e.buyProperty(s, 'p0', 'boardwalk');
      final d = s.prompts.single as DosarPrompt;
      expect(d.fee, 50);
      s = e.romanian.resolveDosar(s, d.id, payStamp: false);
      expect(e.economy.rent(s, 'boardwalk').amount, 0);
      expect(e.economy.rent(s.copyWith(round: 2), 'boardwalk').amount, 0);
      expect(e.economy.rent(s.copyWith(round: 3), 'boardwalk').amount, 50);
    });

    test('no dosar on a roll of 15+', () {
      final e = engineWith([15]);
      final s = e.buyProperty(ro(e), 'p0', 'boardwalk');
      expect(s.prompts, isEmpty);
    });

    test('macro event after round 6, lasting rounds 7–8', () {
      // 6 round-ends: audits after 3 and 6 draw one value each, the macro one.
      final e = engineWith([0, 0, 0]);
      var s = ro(e);
      s = advanceTo(e, s, 7);
      expect(s.macro!.type, MacroEventType.inflation);
      expect(s.macro!.startRound, 7);
      expect(s.macro!.endRound, 8);
      expect(e.economy.goPayout(s), 240);
      expect(e.economy.fee(s, 200), 240);
      expect(e.economy.goPayout(s.copyWith(round: 9)), 200);
    });

    test('Black Friday: next purchase 15% off, once', () {
      final e = engineWith([99, 99]);
      var s = ro(e).copyWith(
          macro: const MacroEvent(
              type: MacroEventType.blackFriday, startRound: 1, endRound: 2));
      s = e.buyProperty(s, 'p0', 'boardwalk');
      expect(s.player('p0').cash, 1500 - 340);
      s = e.buyProperty(s, 'p0', 'parkplace');
      expect(s.player('p0').cash, 1500 - 340 - 350);
    });
  });
}

// ignore: constant_identifier_names
const RomanianStats80 = 80;
