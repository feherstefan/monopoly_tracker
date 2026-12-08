/// One side of a trade: what this player hands over.
class TradeSide {
  const TradeSide({
    required this.playerId,
    this.cash = 0,
    this.propertyIds = const [],
    this.jailCards = 0,
  });

  final String playerId;
  final int cash;
  final List<String> propertyIds;
  final int jailCards;

  bool get isEmpty => cash == 0 && propertyIds.isEmpty && jailCards == 0;

  TradeSide copyWith({int? cash, List<String>? propertyIds, int? jailCards}) =>
      TradeSide(
        playerId: playerId,
        cash: cash ?? this.cash,
        propertyIds: propertyIds ?? this.propertyIds,
        jailCards: jailCards ?? this.jailCards,
      );

  Map<String, dynamic> toJson() => {
        'playerId': playerId,
        'cash': cash,
        'propertyIds': propertyIds,
        'jailCards': jailCards,
      };

  /// Throws [FormatException] on a malformed side.
  factory TradeSide.fromJson(Map<String, dynamic> j) {
    final id = j['playerId'];
    final cash = j['cash'] ?? 0;
    final cards = j['jailCards'] ?? 0;
    final props = j['propertyIds'] ?? const [];
    if (id is! String || cash is! int || cards is! int || props is! List) {
      throw const FormatException('Malformed trade side');
    }
    if (props.any((p) => p is! String)) {
      throw const FormatException('Malformed trade deed list');
    }
    return TradeSide(
      playerId: id,
      cash: cash,
      propertyIds: List<String>.unmodifiable(props.cast<String>()),
      jailCards: cards,
    );
  }
}

/// Executed atomically by the engine: either everything moves or nothing.
class TradeOffer {
  const TradeOffer({required this.a, required this.b});

  final TradeSide a;
  final TradeSide b;

  bool get isEmpty => a.isEmpty && b.isEmpty;

  Map<String, dynamic> toJson() => {'a': a.toJson(), 'b': b.toJson()};

  /// Throws [FormatException] on a malformed offer.
  factory TradeOffer.fromJson(Map<String, dynamic> j) {
    final a = j['a'], b = j['b'];
    if (a is! Map || b is! Map) {
      throw const FormatException('Malformed trade offer');
    }
    return TradeOffer(
      a: TradeSide.fromJson(Map<String, dynamic>.from(a)),
      b: TradeSide.fromJson(Map<String, dynamic>.from(b)),
    );
  }
}
