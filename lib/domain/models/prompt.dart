/// Decisions the engine is waiting on. They live in [GameState] so they
/// survive restarts and are undone together with the action that raised them.
sealed class Prompt {
  const Prompt({required this.id, required this.playerId});

  final int id;
  final String playerId;

  Map<String, dynamic> toJson();

  static Prompt fromJson(Map<String, dynamic> j) {
    final id = j['id'] as int;
    final playerId = j['playerId'] as String;
    return switch (j['kind'] as String) {
      'tax' => TaxPrompt(
          id: id,
          playerId: playerId,
          rent: j['rent'] as int,
          tax: j['tax'] as int,
          propertyId: j['propertyId'] as String?),
      'audit' => AuditPrompt(
          id: id,
          playerId: playerId,
          evaded: j['evaded'] as int,
          fine: j['fine'] as int,
          bribeCost: j['bribeCost'] as int,
          bribeChance: j['bribeChance'] as int),
      'auditClean' => AuditCleanPrompt(id: id, playerId: playerId),
      'dosar' => DosarPrompt(
          id: id,
          playerId: playerId,
          propertyId: j['propertyId'] as String,
          fee: j['fee'] as int),
      'macro' => MacroPrompt(id: id, playerId: playerId),
      _ => throw ArgumentError('Unknown prompt ${j['kind']}'),
    };
  }
}

/// Romanian Mode: declare 15% income tax on collected rent, or evade it.
class TaxPrompt extends Prompt {
  const TaxPrompt({
    required super.id,
    required super.playerId,
    required this.rent,
    required this.tax,
    this.propertyId,
  });

  final int rent;
  final int tax;
  final String? propertyId;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'tax',
        'id': id,
        'playerId': playerId,
        'rent': rent,
        'tax': tax,
        'propertyId': propertyId,
      };
}

/// ANAF caught someone with evaded money: pay, or try a Șpagă.
class AuditPrompt extends Prompt {
  const AuditPrompt({
    required super.id,
    required super.playerId,
    required this.evaded,
    required this.fine,
    required this.bribeCost,
    required this.bribeChance,
  });

  final int evaded;
  final int fine;
  final int bribeCost;

  /// Percent.
  final int bribeChance;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'audit',
        'id': id,
        'playerId': playerId,
        'evaded': evaded,
        'fine': fine,
        'bribeCost': bribeCost,
        'bribeChance': bribeChance,
      };
}

/// ANAF audited someone clean. Acknowledge only.
class AuditCleanPrompt extends Prompt {
  const AuditCleanPrompt({required super.id, required super.playerId});

  @override
  Map<String, dynamic> toJson() =>
      {'kind': 'auditClean', 'id': id, 'playerId': playerId};
}

/// Dosar cu Șină: pay the stamp fee, or the deed waits a round for rent.
class DosarPrompt extends Prompt {
  const DosarPrompt({
    required super.id,
    required super.playerId,
    required this.propertyId,
    required this.fee,
  });

  final String propertyId;
  final int fee;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'dosar',
        'id': id,
        'playerId': playerId,
        'propertyId': propertyId,
        'fee': fee,
      };
}

/// A ROBOR / IRCC macro event just started. Acknowledge only; the event
/// itself lives in [GameState.macro]. `playerId` is the active player.
class MacroPrompt extends Prompt {
  const MacroPrompt({required super.id, required super.playerId});

  @override
  Map<String, dynamic> toJson() =>
      {'kind': 'macro', 'id': id, 'playerId': playerId};
}
