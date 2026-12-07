import 'copy.dart';

/// Mutable-in-play state of one property. Absent from the map = owned by the bank.
class Deed {
  const Deed({
    required this.propertyId,
    required this.ownerId,
    this.houses = 0,
    this.mortgaged = false,
    this.rentBlockedThroughRound,
  });

  static const int hotel = 5;

  final String propertyId;
  final String ownerId;

  /// 0..4 houses, 5 = hotel.
  final int houses;
  final bool mortgaged;

  /// Dosar cu Șină: the deed collects no rent while `round <= this`.
  final int? rentBlockedThroughRound;

  bool get hasHotel => houses == hotel;

  Deed copyWith({
    String? ownerId,
    int? houses,
    bool? mortgaged,
    Object? rentBlockedThroughRound = unset,
  }) =>
      Deed(
        propertyId: propertyId,
        ownerId: ownerId ?? this.ownerId,
        houses: houses ?? this.houses,
        mortgaged: mortgaged ?? this.mortgaged,
        rentBlockedThroughRound:
            pick(rentBlockedThroughRound, this.rentBlockedThroughRound),
      );

  Map<String, dynamic> toJson() => {
        'propertyId': propertyId,
        'ownerId': ownerId,
        'houses': houses,
        'mortgaged': mortgaged,
        'rentBlockedThroughRound': rentBlockedThroughRound,
      };

  factory Deed.fromJson(Map<String, dynamic> j) => Deed(
        propertyId: j['propertyId'] as String,
        ownerId: j['ownerId'] as String,
        houses: j['houses'] as int,
        mortgaged: j['mortgaged'] as bool,
        rentBlockedThroughRound: j['rentBlockedThroughRound'] as int?,
      );
}
