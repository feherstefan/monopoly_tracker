import '../models/deed.dart';
import '../models/game_state.dart';
import '../models/ledger_entry.dart';
import '../models/loan.dart';
import '../models/macro_event.dart';
import '../models/player.dart';
import '../models/prompt.dart';
import 'economy.dart';
import 'game_engine.dart';
import 'rule_error.dart';
import 'rule_layer.dart';

/// Romanian Mode: a [RuleLayer] of hooks plus the mode's own actions.
///
/// Every number in here comes straight from the spec; the constants are
/// named so the tests read like the rulebook.
class RomanianRules extends RuleLayer {
  RomanianRules(this.engine);

  final GameEngine engine;
  Economy get _eco => engine.economy;

  // Income tax, Fără Factură, ANAF
  static const int incomeTaxPercent = 15;
  static const int evadeRisk = 10;
  static const int faraFacturaDiscount = 25;
  static const int faraFacturaRisk = 15;
  static const int auditEveryRounds = 3;
  static const int bribePercent = 35;
  static const int bribeBaseChance = 50;
  static const int bribeChanceStep = 10;
  static const int bribeMinChance = 10;

  // Cămătari
  static const int earlyLoanCap = 500;
  static const int earlyLoanRounds = 5;
  static const int loanCapPercent = 50;

  // Ciordeală
  static const int thiefCooldown = 4;
  static const int victimShield = 2;
  static const int pickpocketChance = 45;
  static const int stealPercent = 12;
  static const int stealCap = 250;
  static const int failPenaltyFlat = 100;
  static const int failPenaltyPercent = 10;

  // Păcănele
  static const int slotMaxBet = 200;
  static const int slotMaxBetPercent = 25;
  static const int slotMinCash = 100;
  static const int slotLoseOdds = 57;
  static const int slotWinOdds = 40; // 2x
  // remaining 3: jackpot 4x

  // Dosar cu Șină
  static const int dosarChance = 15;
  static const int dosarFee = 50;

  void _requireRomanian(GameState s) =>
      require(s.isRomanian, RuleError.notRomanian);

  GameState _ro(
          GameState s, String id, RomanianStats Function(RomanianStats) f) =>
      s.updatePlayer(id, (p) => p.copyWith(ro: f(p.ro)));

  T _prompt<T extends Prompt>(GameState s, int promptId) {
    for (final p in s.prompts) {
      if (p.id == promptId && p is T) return p;
    }
    throw const RuleException(RuleError.promptMissing);
  }

  // =====================================================================
  // A. Income tax, Fără Factură, ANAF audits, Șpagă
  // =====================================================================

  @override
  GameState onRentCollected(
      GameState s, String ownerId, int rent, String? propertyId) {
    final tax = _eco.fee(s, percentOf(rent, incomeTaxPercent));
    if (tax <= 0) return s;
    return s.ask((id) => TaxPrompt(
        id: id,
        playerId: ownerId,
        rent: rent,
        tax: tax,
        propertyId: propertyId));
  }

  /// Declare & pay the 15%, or evade: the tax joins `evadedTotal` and
  /// audit risk rises by 10.
  GameState resolveTax(GameState s, int promptId, {required bool declare}) {
    final p = _prompt<TaxPrompt>(s, promptId);
    s = s.dismissPrompt(promptId);
    if (declare) {
      final sink = engine.feeSink(s);
      s = engine.move(s, p.playerId, sink, p.tax);
      return s.log(LedgerType.taxDeclared,
          from: p.playerId, to: sink, amount: p.tax, detail: {'rent': p.rent});
    }
    s = _ro(
        s,
        p.playerId,
        (r) =>
            r.copyWith(evadedTotal: r.evadedTotal + p.tax).addRisk(evadeRisk));
    return s.log(LedgerType.taxEvaded,
        from: p.playerId,
        amount: p.tax,
        detail: {'risk': s.player(p.playerId).ro.auditRisk});
  }

  /// Price of one Fără Factură building and the amount it hides from ANAF.
  ({int cost, int saved}) faraFacturaQuote(String propertyId) {
    final full = engine.board[propertyId].houseCost;
    final saved = percentOf(full, faraFacturaDiscount);
    return (cost: full - saved, saved: saved);
  }

  /// Builds at 25% off. The saving is added to `evadedTotal`, risk +15.
  GameState buildFaraFactura(GameState s, String playerId, String propertyId) {
    _requireRomanian(s);
    final q = faraFacturaQuote(propertyId);
    final risk = s.player(playerId).ro.addRisk(faraFacturaRisk).auditRisk;
    // One action, one passbook line: the build line carries the saving
    // and the new risk as its proof.
    s = engine.build(s, playerId, propertyId,
        cost: q.cost, detail: {'faraFactura': q.saved, 'risk': risk});
    return _ro(
        s,
        playerId,
        (r) => r
            .copyWith(evadedTotal: r.evadedTotal + q.saved)
            .addRisk(faraFacturaRisk));
  }

  /// Weighted roll on audit risk among live players.
  String pickAuditTarget(GameState s) {
    final live = s.livePlayers;
    final total = live.fold<int>(0, (sum, p) => sum + p.ro.auditRisk);
    var roll = engine.random.nextInt(total);
    for (final p in live) {
      roll -= p.ro.auditRisk;
      if (roll < 0) return p.id;
    }
    return live.last.id;
  }

  /// `max(10, 50 − successfulBribes × 10)`, in percent.
  static int bribeChance(int successfulBribes) {
    final c = bribeBaseChance - successfulBribes * bribeChanceStep;
    return c < bribeMinChance ? bribeMinChance : c;
  }

  /// Fine = `(evadedTotal × 2) + 100`, +20% during Inflation.
  int auditFine(GameState s, int evaded) => _eco.fee(s, evaded * 2 + 100);

  GameState runAudit(GameState s) {
    if (s.livePlayers.isEmpty) return s;
    final targetId = pickAuditTarget(s);
    final target = s.player(targetId);
    final evaded = target.ro.evadedTotal;
    if (evaded == 0) {
      s = _ro(s, targetId,
          (r) => r.copyWith(auditRisk: RomanianStats.initialAuditRisk));
      s = s.log(LedgerType.auditClean, to: targetId);
      return s.ask((id) => AuditCleanPrompt(id: id, playerId: targetId));
    }
    final fine = auditFine(s, evaded);
    return s.ask((id) => AuditPrompt(
          id: id,
          playerId: targetId,
          evaded: evaded,
          fine: fine,
          bribeCost: percentOf(fine, bribePercent),
          bribeChance: bribeChance(target.ro.successfulBribes),
        ));
  }

  /// Pays the ANAF fine, or attempts the Șpagă (35% of the fine).
  /// Success waives the fine. Failure loses the bribe, pays the fine in full
  /// and goes to jail. Either way the slate is wiped: evaded 0, risk 5%.
  GameState resolveAudit(GameState s, int promptId, {required bool bribe}) {
    final p = _prompt<AuditPrompt>(s, promptId);
    if (bribe) {
      require(
          s.player(p.playerId).cash >= p.bribeCost, RuleError.insufficientCash);
    }
    s = s.dismissPrompt(promptId);
    final sink = engine.feeSink(s);

    if (!bribe) {
      s = engine.move(s, p.playerId, sink, p.fine);
      s = s.log(LedgerType.auditFinePaid,
          from: p.playerId,
          to: sink,
          amount: p.fine,
          detail: {'evaded': p.evaded});
    } else {
      s = engine.move(s, p.playerId, GameState.bankId, p.bribeCost);
      final success = engine.random.nextInt(100) < p.bribeChance;
      if (success) {
        s = _ro(s, p.playerId,
            (r) => r.copyWith(successfulBribes: r.successfulBribes + 1));
        s = s.log(LedgerType.bribeSuccess,
            from: p.playerId,
            to: GameState.bankId,
            amount: p.bribeCost,
            detail: {'fine': p.fine, 'chance': p.bribeChance});
      } else {
        s = engine.move(s, p.playerId, sink, p.fine);
        s = s.log(LedgerType.bribeFailed,
            from: p.playerId,
            to: sink,
            amount: p.bribeCost + p.fine,
            detail: {
              'fine': p.fine,
              'bribe': p.bribeCost,
              'chance': p.bribeChance
            });
        s = engine.sendToJail(s, p.playerId);
      }
    }
    return _ro(
        s,
        p.playerId,
        (r) => r.copyWith(
            evadedTotal: 0, auditRisk: RomanianStats.initialAuditRisk));
  }

  // =====================================================================
  // B. Cămătari and player-to-player loans
  // =====================================================================

  /// 500 flat during rounds 1–5, then 50% of current net worth.
  int camatarCap(GameState s, String playerId) {
    if (s.round <= earlyLoanRounds) return earlyLoanCap;
    final worth = _eco.netWorth(s, playerId);
    return worth <= 0 ? 0 : percentFloor(worth, loanCapPercent);
  }

  GameState takeCamatarLoan(GameState s, String playerId, int amount) {
    _requireRomanian(s);
    require(!s.player(playerId).bankrupt, RuleError.playerBankrupt);
    require(s.camatarLoanOf(playerId) == null, RuleError.loanAlreadyActive);
    require(amount > 0, RuleError.invalidAmount);
    require(amount <= camatarCap(s, playerId), RuleError.loanOverCap);
    final next = s.seq + 1;
    s = s.copyWith(seq: next, loans: [
      ...s.loans,
      Loan(
        id: 'L$next',
        kind: LoanKind.camatar,
        lenderId: GameState.bankId,
        borrowerId: playerId,
        principal: amount,
        ratePercent: Loan.camatarRate,
        createdRound: s.round,
      ),
    ]);
    s = engine.move(s, GameState.bankId, playerId, amount);
    return s.log(LedgerType.camatarLoan,
        from: GameState.bankId, to: playerId, amount: amount);
  }

  /// Player lends to player at a negotiated per-round rate.
  GameState createPlayerLoan(GameState s,
      {required String lenderId,
      required String borrowerId,
      required int principal,
      required int ratePercent}) {
    _requireRomanian(s);
    require(lenderId != borrowerId, RuleError.samePlayer);
    require(principal > 0 && ratePercent >= 0, RuleError.invalidAmount);
    require(s.player(lenderId).cash >= principal, RuleError.insufficientCash);
    final next = s.seq + 1;
    s = s.copyWith(seq: next, loans: [
      ...s.loans,
      Loan(
        id: 'L$next',
        kind: LoanKind.playerToPlayer,
        lenderId: lenderId,
        borrowerId: borrowerId,
        principal: principal,
        ratePercent: ratePercent,
        createdRound: s.round,
      ),
    ]);
    s = engine.move(s, lenderId, borrowerId, principal);
    return s.log(LedgerType.p2pLoan,
        from: lenderId,
        to: borrowerId,
        amount: principal,
        detail: {'rate': ratePercent});
  }

  /// Pays down principal; the loan closes at zero.
  GameState repayLoan(GameState s, String loanId, int amount) {
    final loan = s.loans.firstWhere((l) => l.id == loanId);
    require(amount > 0 && amount <= loan.principal, RuleError.invalidAmount);
    require(
        s.player(loan.borrowerId).cash >= amount, RuleError.insufficientCash);
    s = engine.move(s, loan.borrowerId, loan.lenderId, amount);
    final left = loan.principal - amount;
    s = s.copyWith(loans: [
      for (final l in s.loans)
        if (l.id != loanId) l else if (left > 0) l.copyWith(principal: left),
    ]);
    return s.log(LedgerType.loanRepaid,
        from: loan.borrowerId,
        to: loan.lenderId,
        amount: amount,
        detail: {'left': left, 'kind': loan.kind.name});
  }

  /// Cheapest unmortgaged deed, by list price.
  Deed? cheapestUnmortgaged(GameState s, String playerId) {
    Deed? best;
    for (final d in s.deedsOf(playerId)) {
      if (d.mortgaged) continue;
      if (best == null ||
          engine.board[d.propertyId].price <
              engine.board[best.propertyId].price) {
        best = d;
      }
    }
    return best;
  }

  /// Interest due at the start of the borrower's turn, auto-deducted.
  @override
  GameState onTurnStart(GameState s, String playerId) {
    s = _ro(s, playerId, (r) => r.copyWith(spunThisTurn: false));
    for (final loan
        in s.loans.where((l) => l.borrowerId == playerId).toList()) {
      s = _chargeInterest(s, loan);
    }
    return s;
  }

  GameState _chargeInterest(GameState s, Loan loan) {
    final rate = _eco.loanRate(s, loan.ratePercent);
    final interest = percentOf(loan.principal, rate);
    if (interest <= 0) return s;
    final borrower = s.player(loan.borrowerId);
    final detail = {'rate': rate, 'kind': loan.kind.name};

    if (borrower.cash >= interest) {
      s = engine.move(s, loan.borrowerId, loan.lenderId, interest);
      return s.log(LedgerType.loanInterest,
          from: loan.borrowerId,
          to: loan.lenderId,
          amount: interest,
          detail: detail);
    }

    final missed = loan.missedPayments + 1;
    GameState replace(Loan l) =>
        s.copyWith(loans: [for (final x in s.loans) x.id == l.id ? l : x]);

    // Player loans, and a cămătar's first miss: interest compounds.
    final seizeNow = loan.kind == LoanKind.camatar && missed >= 2;
    final seized = seizeNow ? cheapestUnmortgaged(s, loan.borrowerId) : null;
    if (seized == null) {
      s = replace(loan.copyWith(
          principal: loan.principal + interest, missedPayments: missed));
      return s.log(LedgerType.loanMissed,
          from: loan.borrowerId,
          to: loan.lenderId,
          amount: interest,
          detail: {...detail, 'missed': missed});
    }

    // A cămătar's second miss: the cheapest unmortgaged deed goes to the bank.
    s = replace(loan.copyWith(missedPayments: 0));
    s = s.removeDeed(seized.propertyId);
    return s.log(LedgerType.loanSeizure,
        from: loan.borrowerId,
        to: GameState.bankId,
        propertyIds: [seized.propertyId],
        detail: {...detail, 'missed': missed});
  }

  // =====================================================================
  // C. Ciordeală
  // =====================================================================

  bool thiefReady(GameState s, String thiefId) {
    final last = s.player(thiefId).ro.lastPickpocketRound;
    return last == null || s.round - last >= thiefCooldown;
  }

  bool victimShielded(GameState s, String victimId) =>
      s.round < s.player(victimId).ro.shieldUntilRound;

  int stealAmount(int victimCash) {
    if (victimCash <= 0) return 0;
    final take = percentOf(victimCash, stealPercent);
    return take > stealCap ? stealCap : take;
  }

  int failPenalty(int thiefCash) {
    final pct = thiefCash > 0 ? percentOf(thiefCash, failPenaltyPercent) : 0;
    return pct > failPenaltyFlat ? pct : failPenaltyFlat;
  }

  GameState pickpocket(GameState s, String thiefId, String victimId) {
    _requireRomanian(s);
    require(thiefId != victimId, RuleError.samePlayer);
    require(!s.player(victimId).bankrupt, RuleError.playerBankrupt);
    require(thiefReady(s, thiefId), RuleError.thiefCooldown);
    require(!victimShielded(s, victimId), RuleError.victimShielded);

    final success = engine.random.nextInt(100) < pickpocketChance;
    s = _ro(s, thiefId, (r) => r.copyWith(lastPickpocketRound: s.round));
    s = _ro(s, victimId,
        (r) => r.copyWith(shieldUntilRound: s.round + victimShield));
    if (success) {
      final take = stealAmount(s.player(victimId).cash);
      s = engine.move(s, victimId, thiefId, take);
      return s.log(LedgerType.pickpocketSuccess,
          from: victimId, to: thiefId, amount: take);
    }
    final penalty = failPenalty(s.player(thiefId).cash);
    s = engine.move(s, thiefId, victimId, penalty);
    return s.log(LedgerType.pickpocketFailed,
        from: thiefId, to: victimId, amount: penalty);
  }

  // =====================================================================
  // D. Păcănele
  // =====================================================================

  /// `min(200, 25% of cash)`.
  int maxBet(GameState s, String playerId) {
    final quarter = percentFloor(s.player(playerId).cash, slotMaxBetPercent);
    return quarter < slotMaxBet ? quarter : slotMaxBet;
  }

  /// Guardrail: no gambling on a cămătar loan or under 100 cash.
  RuleError? slotBlock(GameState s, String playerId) {
    final p = s.player(playerId);
    if (s.camatarLoanOf(playerId) != null) return RuleError.gamblingWithLoan;
    if (p.cash < slotMinCash) return RuleError.gamblingTooPoor;
    if (p.ro.spunThisTurn) return RuleError.alreadySpun;
    return null;
  }

  /// 57% lose · 40% win 2× · 3% jackpot 4×.
  GameState spin(GameState s, String playerId, int bet) {
    _requireRomanian(s);
    final block = slotBlock(s, playerId);
    if (block != null) throw RuleException(block);
    require(bet > 0, RuleError.invalidAmount);
    require(bet <= maxBet(s, playerId), RuleError.betTooHigh);

    final roll = engine.random.nextInt(100);
    s = _ro(s, playerId, (r) => r.copyWith(spunThisTurn: true));
    if (roll < slotLoseOdds) {
      s = engine.move(s, playerId, GameState.bankId, bet);
      return s.log(LedgerType.slotLose,
          from: playerId,
          to: GameState.bankId,
          amount: bet,
          detail: {'bet': bet});
    }
    final jackpot = roll >= slotLoseOdds + slotWinOdds;
    final net = bet * (jackpot ? 4 : 2) - bet;
    s = engine.move(s, GameState.bankId, playerId, net);
    return s.log(jackpot ? LedgerType.slotJackpot : LedgerType.slotWin,
        from: GameState.bankId,
        to: playerId,
        amount: net,
        detail: {'bet': bet});
  }

  // =====================================================================
  // E. Dosar cu Șină and ROBOR / IRCC
  // =====================================================================

  GameState _maybeDosar(GameState s, String playerId, String propertyId) {
    if (engine.random.nextInt(100) >= dosarChance) return s;
    final fee = _eco.fee(s, dosarFee);
    return s.ask((id) => DosarPrompt(
        id: id, playerId: playerId, propertyId: propertyId, fee: fee));
  }

  @override
  GameState onPropertyAcquired(
          GameState s, String playerId, String propertyId) =>
      _maybeDosar(s, playerId, propertyId);

  @override
  GameState onHotelBuilt(GameState s, String playerId, String propertyId) =>
      _maybeDosar(s, playerId, propertyId);

  /// Pay the 50 stamp, or the deed collects no rent through next round.
  GameState resolveDosar(GameState s, int promptId, {required bool payStamp}) {
    final p = _prompt<DosarPrompt>(s, promptId);
    s = s.dismissPrompt(promptId);
    if (payStamp) {
      final sink = engine.feeSink(s);
      s = engine.move(s, p.playerId, sink, p.fee);
      return s.log(LedgerType.dosarStamp,
          from: p.playerId,
          to: sink,
          amount: p.fee,
          propertyIds: [p.propertyId]);
    }
    final deed = s.deeds[p.propertyId];
    if (deed != null) {
      s = s.putDeed(deed.copyWith(rentBlockedThroughRound: s.round + 1));
    }
    return s.log(LedgerType.dosarWait,
        from: p.playerId,
        propertyIds: [p.propertyId],
        detail: {'until': s.round + 1});
  }

  GameState startMacro(GameState s, MacroEventType type) {
    s = s.copyWith(
        macro: MacroEvent(
            type: type,
            startRound: s.round,
            endRound: s.round + MacroEvent.durationRounds - 1));
    s = s.log(LedgerType.macroStarted, detail: {'event': type.name});
    final active = s.activePlayer.id;
    return s.ask((id) => MacroPrompt(id: id, playerId: active));
  }

  /// Audits after every 3rd round; a macro event after every 6th.
  @override
  GameState onRoundEnd(GameState s, int endedRound) {
    if (endedRound % auditEveryRounds == 0) s = runAudit(s);
    if (endedRound % MacroEvent.everyRounds == 0) {
      final type = MacroEventType
          .values[engine.random.nextInt(MacroEventType.values.length)];
      s = startMacro(s, type);
    }
    return s;
  }
}
