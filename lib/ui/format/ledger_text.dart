import 'package:flutter/widgets.dart';

import '../../domain/engine/economy.dart';
import '../../domain/models/board.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/ledger_entry.dart';
import '../../domain/models/macro_event.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../net/protocol.dart';
import 'format.dart';

enum StampKind { paid, received, anaf, seized, dosar }

enum MoneyFlow { toBank, fromBank, between, none }

/// A passbook line, localised from a [LedgerEntry]: what happened, the math
/// that proves it, and which stamp lands on it.
class LedgerText {
  const LedgerText({
    required this.title,
    this.proof,
    required this.amount,
    required this.flow,
    this.stamp,
  });

  final String title;
  final String? proof;
  final int amount;
  final MoneyFlow flow;
  final StampKind? stamp;

  static LedgerText of(
      BuildContext context, GameState s, Board board, LedgerEntry e) {
    final l = context.l10n;
    String name(String? id) {
      if (id == null) return '';
      if (id == GameState.bankId) return l.theBank;
      if (id == GameState.potId) return l.ruleFreeParking;
      return s.tryPlayer(id)?.name ?? id;
    }

    String prop([int i = 0]) => e.propertyIds.length > i
        ? board.tryGet(e.propertyIds[i])?.name ?? ''
        : '';
    String m(Object? v) => context.money((v as num?)?.toInt() ?? 0);
    int n(String k) => (e.detail[k] as num?)?.toInt() ?? 0;

    final from = name(e.fromId), to = name(e.toId);
    final flow = e.toId == GameState.bankId || e.toId == GameState.potId
        ? MoneyFlow.toBank
        : e.fromId == GameState.bankId || e.fromId == GameState.potId
            ? MoneyFlow.fromBank
            : (e.fromId != null && e.toId != null
                ? MoneyFlow.between
                : MoneyFlow.none);

    LedgerText t(String title,
            {String? proof, StampKind? stamp, MoneyFlow? f, int? amount}) =>
        LedgerText(
            title: title,
            proof: proof,
            amount: amount ?? e.amount,
            flow: f ?? flow,
            stamp: stamp);

    return switch (e.type) {
      LedgerType.gameStarted => t(l.lgGameStarted, f: MoneyFlow.none),
      LedgerType.goSalary => t(l.lgGo(to), stamp: StampKind.received),
      LedgerType.goExact => t(l.lgGoExact(to), stamp: StampKind.received),
      LedgerType.rent => t(l.lgRent(from, to, prop()),
          proof: _rentProof(l, e, context), stamp: StampKind.paid),
      LedgerType.purchase => t(l.lgPurchase(from, prop()),
          proof: e.detail['list'] != null
              ? l.prDiscount(m(e.detail['list']))
              : null,
          stamp: StampKind.paid),
      LedgerType.auction => t(l.lgAuction(from, prop()), stamp: StampKind.paid),
      LedgerType.buildHouse => t(l.lgBuildHouse(from, prop()),
          proof: e.detail['faraFactura'] != null
              ? l.prFaraFactura(m(e.detail['faraFactura']), n('risk'))
              : l.prHouses(n('houses'))),
      LedgerType.buildHotel => t(l.lgBuildHotel(from, prop()),
          proof: e.detail['faraFactura'] != null
              ? l.prFaraFactura(m(e.detail['faraFactura']), n('risk'))
              : null),
      LedgerType.sellBuilding => t(l.lgSell(to, prop())),
      LedgerType.mortgage => t(l.lgMortgage(to, prop())),
      LedgerType.unmortgage => t(l.lgUnmortgage(from, prop()),
          proof: l.prUnmortgage(m(e.detail['value']))),
      LedgerType.transfer => t(l.lgTransfer(from, to), stamp: StampKind.paid),
      LedgerType.bankPayout => t(l.lgBankPayout(to)),
      LedgerType.bankPayment => t(l.lgBankPayment(from)),
      LedgerType.tax => t(l.lgTax(from),
          proof:
              n('base') != e.amount ? l.prTaxBase(m(e.detail['base'])) : null,
          stamp: StampKind.paid),
      LedgerType.potClaim => t(l.lgPotClaim(to), stamp: StampKind.received),
      LedgerType.trade => t(l.lgTrade(from, to),
          proof: l.prTrade(m(e.detail['aCash']), m(e.detail['bCash'])),
          f: MoneyFlow.none),
      LedgerType.jailIn => t(l.lgJailIn(to), f: MoneyFlow.none),
      LedgerType.jailOut => t(l.lgJailOut(from)),
      LedgerType.jailCardGained => t(l.lgJailCardGained(to), f: MoneyFlow.none),
      LedgerType.jailCardUsed => t(l.lgJailCardUsed(from), f: MoneyFlow.none),
      LedgerType.bankruptcy => t(l.lgBankruptcy(from),
          proof: l.prBuildings(m(e.detail['buildings'])),
          stamp: StampKind.seized),
      LedgerType.taxDeclared => t(l.lgTaxDeclared(from),
          proof: l.prOnRent(m(e.detail['rent'])), stamp: StampKind.anaf),
      LedgerType.taxEvaded when isSealed(e) =>
        t(l.lgTaxSealed(from), f: MoneyFlow.none, amount: 0),
      LedgerType.taxEvaded => t(l.lgTaxEvaded(from),
          proof: l.prHid(m(e.amount), n('risk')), f: MoneyFlow.none),
      LedgerType.faraFactura =>
        t(l.lgFaraFactura(from), proof: l.prRisk(n('risk')), f: MoneyFlow.none),
      LedgerType.auditClean =>
        t(l.lgAuditClean(to), stamp: StampKind.anaf, f: MoneyFlow.none),
      LedgerType.auditFinePaid => t(l.lgAuditFine(from),
          proof: l.prFine(m(e.detail['evaded'])), stamp: StampKind.anaf),
      LedgerType.bribeSuccess => t(l.lgBribeOk(from),
          proof: l.prBribeOk(n('chance'), m(e.detail['fine']))),
      LedgerType.bribeFailed => t(l.lgBribeFail(from),
          proof: l.prBribeFail(m(e.detail['bribe']), m(e.detail['fine'])),
          stamp: StampKind.anaf),
      LedgerType.camatarLoan => t(l.lgCamatar(to), proof: l.prRate(15)),
      LedgerType.loanInterest => t(l.lgInterest(from),
          proof: l.prRate(n('rate')), stamp: StampKind.paid),
      LedgerType.loanMissed => t(l.lgMissed(from),
          proof: l.prMissed(n('rate'), n('missed')), f: MoneyFlow.none),
      LedgerType.loanSeizure =>
        t(l.lgSeizure(prop()), stamp: StampKind.seized, f: MoneyFlow.none),
      LedgerType.loanRepaid => t(l.lgRepaid(from),
          proof: n('left') > 0 ? l.prLeft(m(e.detail['left'])) : l.prPaidOff,
          stamp: StampKind.paid),
      LedgerType.p2pLoan => t(l.lgP2p(from, to), proof: l.prRate(n('rate'))),
      LedgerType.pickpocketSuccess => t(l.lgPickOk(to, from)),
      LedgerType.pickpocketFailed => t(l.lgPickFail(from, to)),
      LedgerType.slotLose => t(l.lgSlot(from), proof: l.slotLose(m(e.amount))),
      LedgerType.slotWin => t(l.lgSlot(to), proof: l.prBet(m(e.detail['bet']))),
      LedgerType.slotJackpot =>
        t(l.lgSlot(to), proof: l.slotJackpot(m(e.amount))),
      LedgerType.dosarStamp => t(l.lgDosarStamp(from), stamp: StampKind.dosar),
      LedgerType.dosarWait => t(l.lgDosarWait(prop()),
          proof: l.prUntil(n('until')),
          stamp: StampKind.dosar,
          f: MoneyFlow.none),
      LedgerType.macroStarted => t(
          l.lgMacro(macroName(
              l, MacroEventType.values.byName(e.detail['event'] as String))),
          f: MoneyFlow.none),
    };
  }

  /// The rent rule with its sum, e.g. "2× full set · base 4 = 8".
  static String _rentProof(AppLocalizations l, LedgerEntry e, BuildContext c) {
    final rule = RentRule.values.byName(e.detail['rule'] as String);
    final count = (e.detail['count'] as num?)?.toInt() ?? 0;
    final dice = (e.detail['dice'] as num?)?.toInt() ?? 0;
    final total = c.money(e.amount);
    return switch (rule) {
      RentRule.base => '${l.prBase} = $total',
      RentRule.fullSet => '${l.prFullSet(c.money(e.amount ~/ 2))} = $total',
      RentRule.houses => '${l.prHouses(count)} = $total',
      RentRule.hotel => '${l.prHotel} = $total',
      RentRule.railroads => '${l.prRailroads(count)} = $total',
      RentRule.utilityOne => '${l.prUtility(dice, 4)} = $total',
      RentRule.utilityBoth => '${l.prUtility(dice, 10)} = $total',
      RentRule.mortgaged => l.prMortgaged,
      RentRule.ownerInJail => l.prJail,
      RentRule.dosarBlocked => l.prDosar,
    };
  }
}

String stampLabel(AppLocalizations l, StampKind k) => switch (k) {
      StampKind.paid => l.stampPaid,
      StampKind.received => l.stampIn,
      StampKind.anaf => l.stampAnaf,
      StampKind.seized => l.stampSeized,
      StampKind.dosar => l.stampDosar,
    };
