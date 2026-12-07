/// Every money or ownership movement the bank records.
///
/// Entries are data, never display strings: the UI localises them from
/// [type] and [detail], so switching language rewrites the whole passbook.
enum LedgerType {
  gameStarted,
  goSalary,
  goExact,
  rent,
  purchase,
  auction,
  buildHouse,
  buildHotel,
  sellBuilding,
  mortgage,
  unmortgage,
  transfer,
  bankPayout,
  bankPayment,
  tax,
  potClaim,
  trade,
  jailIn,
  jailOut,
  jailCardGained,
  jailCardUsed,
  bankruptcy,
  // Romanian Mode
  taxDeclared,
  taxEvaded,
  faraFactura, // legacy: Fără Factură now rides on the build line
  auditClean,
  auditFinePaid,
  bribeSuccess,
  bribeFailed,
  camatarLoan,
  loanInterest,
  loanMissed,
  loanSeizure,
  loanRepaid,
  p2pLoan,
  pickpocketSuccess,
  pickpocketFailed,
  slotLose,
  slotWin,
  slotJackpot,
  dosarStamp,
  dosarWait,
  macroStarted,
}

class LedgerEntry {
  const LedgerEntry({
    required this.seq,
    required this.round,
    required this.type,
    this.fromId,
    this.toId,
    this.amount = 0,
    this.propertyIds = const [],
    this.detail = const {},
  });

  final int seq;
  final int round;
  final LedgerType type;

  /// A player id, [GameState.bankId] or [GameState.potId].
  final String? fromId;
  final String? toId;
  final int amount;
  final List<String> propertyIds;

  /// Proof of the math, e.g. `{'rule': 'fullSet', 'base': 18}`. Values are
  /// JSON primitives only.
  final Map<String, Object?> detail;

  Map<String, dynamic> toJson() => {
        'seq': seq,
        'round': round,
        'type': type.name,
        'fromId': fromId,
        'toId': toId,
        'amount': amount,
        'propertyIds': propertyIds,
        'detail': detail,
      };

  factory LedgerEntry.fromJson(Map<String, dynamic> j) => LedgerEntry(
        seq: j['seq'] as int,
        round: j['round'] as int,
        type: LedgerType.values.byName(j['type'] as String),
        fromId: j['fromId'] as String?,
        toId: j['toId'] as String?,
        amount: j['amount'] as int,
        propertyIds: (j['propertyIds'] as List).cast<String>(),
        detail: Map<String, Object?>.from(j['detail'] as Map),
      );
}
