import 'copy.dart';

/// Romanian Mode's hidden per-player state. Present on every player so that
/// switching modes never loses data; ignored entirely in Vanilla Mode.
class RomanianStats {
  const RomanianStats({
    this.auditRisk = initialAuditRisk,
    this.evadedTotal = 0,
    this.successfulBribes = 0,
    this.lastPickpocketRound,
    this.shieldUntilRound = 0,
    this.spunThisTurn = false,
  });

  static const int initialAuditRisk = 5;
  static const int maxAuditRisk = 80;

  /// Percent, 5..80.
  final int auditRisk;
  final int evadedTotal;
  final int successfulBribes;

  /// Round of this player's last Ciordeală attempt as the thief.
  final int? lastPickpocketRound;

  /// The player cannot be targeted while `round < shieldUntilRound`.
  final int shieldUntilRound;

  /// Păcănele: one spin per turn.
  final bool spunThisTurn;

  RomanianStats copyWith({
    int? auditRisk,
    int? evadedTotal,
    int? successfulBribes,
    Object? lastPickpocketRound = unset,
    int? shieldUntilRound,
    bool? spunThisTurn,
  }) =>
      RomanianStats(
        auditRisk: auditRisk ?? this.auditRisk,
        evadedTotal: evadedTotal ?? this.evadedTotal,
        successfulBribes: successfulBribes ?? this.successfulBribes,
        lastPickpocketRound:
            pick(lastPickpocketRound, this.lastPickpocketRound),
        shieldUntilRound: shieldUntilRound ?? this.shieldUntilRound,
        spunThisTurn: spunThisTurn ?? this.spunThisTurn,
      );

  /// Adds risk, clamped to [maxAuditRisk].
  RomanianStats addRisk(int points) =>
      copyWith(auditRisk: (auditRisk + points).clamp(0, maxAuditRisk));

  Map<String, dynamic> toJson() => {
        'auditRisk': auditRisk,
        'evadedTotal': evadedTotal,
        'successfulBribes': successfulBribes,
        'lastPickpocketRound': lastPickpocketRound,
        'shieldUntilRound': shieldUntilRound,
        'spunThisTurn': spunThisTurn,
      };

  factory RomanianStats.fromJson(Map<String, dynamic> j) => RomanianStats(
        auditRisk: j['auditRisk'] as int,
        evadedTotal: j['evadedTotal'] as int,
        successfulBribes: j['successfulBribes'] as int,
        lastPickpocketRound: j['lastPickpocketRound'] as int?,
        shieldUntilRound: j['shieldUntilRound'] as int,
        spunThisTurn: j['spunThisTurn'] as bool,
      );
}

class Player {
  const Player({
    required this.id,
    required this.name,
    required this.cash,
    required this.colorIndex,
    this.inJail = false,
    this.jailCards = 0,
    this.bankrupt = false,
    this.ro = const RomanianStats(),
  });

  final String id;
  final String name;

  /// Liquid cash. May go negative after a forced payment (rent, fines);
  /// the UI then pushes the player to mortgage, sell or go bankrupt.
  final int cash;

  /// Index into the token palette.
  final int colorIndex;
  final bool inJail;
  final int jailCards;
  final bool bankrupt;
  final RomanianStats ro;

  bool get inDebt => cash < 0;

  Player copyWith({
    String? name,
    int? cash,
    int? colorIndex,
    bool? inJail,
    int? jailCards,
    bool? bankrupt,
    RomanianStats? ro,
  }) =>
      Player(
        id: id,
        name: name ?? this.name,
        cash: cash ?? this.cash,
        colorIndex: colorIndex ?? this.colorIndex,
        inJail: inJail ?? this.inJail,
        jailCards: jailCards ?? this.jailCards,
        bankrupt: bankrupt ?? this.bankrupt,
        ro: ro ?? this.ro,
      );

  Player credit(int amount) => copyWith(cash: cash + amount);
  Player debit(int amount) => copyWith(cash: cash - amount);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'cash': cash,
        'colorIndex': colorIndex,
        'inJail': inJail,
        'jailCards': jailCards,
        'bankrupt': bankrupt,
        'ro': ro.toJson(),
      };

  factory Player.fromJson(Map<String, dynamic> j) => Player(
        id: j['id'] as String,
        name: j['name'] as String,
        cash: j['cash'] as int,
        colorIndex: j['colorIndex'] as int,
        inJail: j['inJail'] as bool,
        jailCards: j['jailCards'] as int,
        bankrupt: j['bankrupt'] as bool,
        ro: RomanianStats.fromJson(j['ro'] as Map<String, dynamic>),
      );
}
