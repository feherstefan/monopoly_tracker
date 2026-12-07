enum GameMode { vanilla, romanian }

class HouseRules {
  const HouseRules({
    this.freeParkingPot = false,
    this.doubleGoOnExact = false,
    this.noRentInJail = false,
  });

  /// Fines and taxes go into a jackpot claimable on Free Parking.
  final bool freeParkingPot;

  /// Landing exactly on GO pays double.
  final bool doubleGoOnExact;

  /// A jailed owner collects no rent.
  final bool noRentInJail;

  HouseRules copyWith({
    bool? freeParkingPot,
    bool? doubleGoOnExact,
    bool? noRentInJail,
  }) =>
      HouseRules(
        freeParkingPot: freeParkingPot ?? this.freeParkingPot,
        doubleGoOnExact: doubleGoOnExact ?? this.doubleGoOnExact,
        noRentInJail: noRentInJail ?? this.noRentInJail,
      );

  Map<String, dynamic> toJson() => {
        'freeParkingPot': freeParkingPot,
        'doubleGoOnExact': doubleGoOnExact,
        'noRentInJail': noRentInJail,
      };

  factory HouseRules.fromJson(Map<String, dynamic> j) => HouseRules(
        freeParkingPot: j['freeParkingPot'] as bool,
        doubleGoOnExact: j['doubleGoOnExact'] as bool,
        noRentInJail: j['noRentInJail'] as bool,
      );
}

class GameSettings {
  const GameSettings({
    this.mode = GameMode.vanilla,
    this.boardId = 'classic',
    this.startingCash = 1500,
    this.goSalary = 200,
    this.houseRules = const HouseRules(),
  });

  final GameMode mode;
  final String boardId;
  final int startingCash;
  final int goSalary;
  final HouseRules houseRules;

  bool get isRomanian => mode == GameMode.romanian;

  GameSettings copyWith({
    GameMode? mode,
    int? startingCash,
    int? goSalary,
    HouseRules? houseRules,
  }) =>
      GameSettings(
        mode: mode ?? this.mode,
        boardId: boardId,
        startingCash: startingCash ?? this.startingCash,
        goSalary: goSalary ?? this.goSalary,
        houseRules: houseRules ?? this.houseRules,
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'boardId': boardId,
        'startingCash': startingCash,
        'goSalary': goSalary,
        'houseRules': houseRules.toJson(),
      };

  factory GameSettings.fromJson(Map<String, dynamic> j) => GameSettings(
        mode: GameMode.values.byName(j['mode'] as String),
        boardId: j['boardId'] as String,
        startingCash: j['startingCash'] as int,
        goSalary: j['goSalary'] as int,
        houseRules:
            HouseRules.fromJson(j['houseRules'] as Map<String, dynamic>),
      );
}
