/// ROBOR / IRCC macro events: one every 6 rounds, lasting 2 rounds.
enum MacroEventType {
  /// GO payout +20%, all bank fines/taxes +20%.
  inflation,

  /// Interest on all active loans doubles.
  rateHike,

  /// The next property purchase is 15% off.
  blackFriday,
}

class MacroEvent {
  const MacroEvent({
    required this.type,
    required this.startRound,
    required this.endRound,
    this.consumed = false,
  });

  static const int everyRounds = 6;
  static const int durationRounds = 2;

  final MacroEventType type;
  final int startRound;

  /// Inclusive.
  final int endRound;

  /// Black Friday is spent by the first purchase in its window.
  final bool consumed;

  bool isActive(int round) =>
      !consumed && round >= startRound && round <= endRound;

  MacroEvent consume() => MacroEvent(
      type: type, startRound: startRound, endRound: endRound, consumed: true);

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'startRound': startRound,
        'endRound': endRound,
        'consumed': consumed,
      };

  factory MacroEvent.fromJson(Map<String, dynamic> j) => MacroEvent(
        type: MacroEventType.values.byName(j['type'] as String),
        startRound: j['startRound'] as int,
        endRound: j['endRound'] as int,
        consumed: j['consumed'] as bool,
      );
}
