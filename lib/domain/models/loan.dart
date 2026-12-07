enum LoanKind {
  /// Cămătar: the loan shark. Lender is the bank side.
  camatar,

  /// A loan between two players with negotiated terms.
  playerToPlayer,
}

class Loan {
  const Loan({
    required this.id,
    required this.kind,
    required this.lenderId,
    required this.borrowerId,
    required this.principal,
    required this.ratePercent,
    required this.createdRound,
    this.missedPayments = 0,
  });

  /// Cămătar interest: 15% per round.
  static const int camatarRate = 15;

  final String id;
  final LoanKind kind;

  /// [GameState.bankId] for a cămătar loan.
  final String lenderId;
  final String borrowerId;
  final int principal;

  /// Per-round interest in percent, before macro modifiers.
  final int ratePercent;
  final int createdRound;
  final int missedPayments;

  Loan copyWith({int? principal, int? missedPayments, String? lenderId}) =>
      Loan(
        id: id,
        kind: kind,
        lenderId: lenderId ?? this.lenderId,
        borrowerId: borrowerId,
        principal: principal ?? this.principal,
        ratePercent: ratePercent,
        createdRound: createdRound,
        missedPayments: missedPayments ?? this.missedPayments,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'lenderId': lenderId,
        'borrowerId': borrowerId,
        'principal': principal,
        'ratePercent': ratePercent,
        'createdRound': createdRound,
        'missedPayments': missedPayments,
      };

  factory Loan.fromJson(Map<String, dynamic> j) => Loan(
        id: j['id'] as String,
        kind: LoanKind.values.byName(j['kind'] as String),
        lenderId: j['lenderId'] as String,
        borrowerId: j['borrowerId'] as String,
        principal: j['principal'] as int,
        ratePercent: j['ratePercent'] as int,
        createdRound: j['createdRound'] as int,
        missedPayments: j['missedPayments'] as int,
      );
}
