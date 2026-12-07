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
}

/// Executed atomically by the engine: either everything moves or nothing.
class TradeOffer {
  const TradeOffer({required this.a, required this.b});

  final TradeSide a;
  final TradeSide b;

  bool get isEmpty => a.isEmpty && b.isEmpty;
}
