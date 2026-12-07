import 'copy.dart';
import 'deed.dart';
import 'game_settings.dart';
import 'ledger_entry.dart';
import 'loan.dart';
import 'macro_event.dart';
import 'player.dart';
import 'prompt.dart';

/// The entire game as one immutable value.
///
/// The engine maps `GameState -> GameState`, which makes undo a pop of a
/// snapshot stack, persistence a JSON dump, and every rule unit-testable.
class GameState {
  GameState({
    required this.settings,
    required List<Player> players,
    this.activeIndex = 0,
    this.round = 1,
    Map<String, Deed> deeds = const {},
    List<Loan> loans = const [],
    List<LedgerEntry> ledger = const [],
    List<Prompt> prompts = const [],
    this.pot = 0,
    this.macro,
    this.seq = 0,
  })  : players = List.unmodifiable(players),
        deeds = Map.unmodifiable(deeds),
        loans = List.unmodifiable(loans),
        ledger = List.unmodifiable(ledger),
        prompts = List.unmodifiable(prompts);

  static const String bankId = 'bank';
  static const String potId = 'pot';

  final GameSettings settings;
  final List<Player> players;
  final int activeIndex;

  /// 1-based. A round ends when the turn wraps back to the first seat.
  final int round;

  /// Owned deeds by property id. Unowned properties are absent.
  final Map<String, Deed> deeds;
  final List<Loan> loans;
  final List<LedgerEntry> ledger;
  final List<Prompt> prompts;

  /// Free Parking jackpot (house rule).
  final int pot;
  final MacroEvent? macro;

  /// Monotonic id source for ledger entries, prompts and loans.
  final int seq;

  bool get isRomanian => settings.isRomanian;
  Player get activePlayer => players[activeIndex];
  List<Player> get livePlayers => players.where((p) => !p.bankrupt).toList();

  Player player(String id) => players.firstWhere((p) => p.id == id);
  Player? tryPlayer(String id) {
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }

  Iterable<Deed> deedsOf(String playerId) =>
      deeds.values.where((d) => d.ownerId == playerId);

  Loan? camatarLoanOf(String playerId) {
    for (final l in loans) {
      if (l.kind == LoanKind.camatar && l.borrowerId == playerId) return l;
    }
    return null;
  }

  MacroEvent? activeMacro() =>
      (macro != null && macro!.isActive(round)) ? macro : null;

  bool macroActive(MacroEventType type) => activeMacro()?.type == type;

  GameState copyWith({
    GameSettings? settings,
    List<Player>? players,
    int? activeIndex,
    int? round,
    Map<String, Deed>? deeds,
    List<Loan>? loans,
    List<LedgerEntry>? ledger,
    List<Prompt>? prompts,
    int? pot,
    Object? macro = unset,
    int? seq,
  }) =>
      GameState(
        settings: settings ?? this.settings,
        players: players ?? this.players,
        activeIndex: activeIndex ?? this.activeIndex,
        round: round ?? this.round,
        deeds: deeds ?? this.deeds,
        loans: loans ?? this.loans,
        ledger: ledger ?? this.ledger,
        prompts: prompts ?? this.prompts,
        pot: pot ?? this.pot,
        macro: pick(macro, this.macro),
        seq: seq ?? this.seq,
      );

  /// Replaces one player by id.
  GameState updatePlayer(String id, Player Function(Player) f) => copyWith(
        players: [for (final p in players) p.id == id ? f(p) : p],
      );

  GameState putDeed(Deed deed) =>
      copyWith(deeds: {...deeds, deed.propertyId: deed});

  GameState removeDeed(String propertyId) =>
      copyWith(deeds: {...deeds}..remove(propertyId));

  /// Appends a ledger entry stamped with the next sequence number.
  GameState log(
    LedgerType type, {
    String? from,
    String? to,
    int amount = 0,
    List<String> propertyIds = const [],
    Map<String, Object?> detail = const {},
  }) {
    final next = seq + 1;
    return copyWith(
      seq: next,
      ledger: [
        ...ledger,
        LedgerEntry(
          seq: next,
          round: round,
          type: type,
          fromId: from,
          toId: to,
          amount: amount,
          propertyIds: propertyIds,
          detail: detail,
        ),
      ],
    );
  }

  /// Enqueues a prompt built with the next sequence number.
  GameState ask(Prompt Function(int id) build) {
    final next = seq + 1;
    return copyWith(seq: next, prompts: [...prompts, build(next)]);
  }

  GameState dismissPrompt(int id) =>
      copyWith(prompts: prompts.where((p) => p.id != id).toList());

  Map<String, dynamic> toJson() => {
        'v': 1,
        'settings': settings.toJson(),
        'players': players.map((p) => p.toJson()).toList(),
        'activeIndex': activeIndex,
        'round': round,
        'deeds': deeds.values.map((d) => d.toJson()).toList(),
        'loans': loans.map((l) => l.toJson()).toList(),
        'ledger': ledger.map((e) => e.toJson()).toList(),
        'prompts': prompts.map((p) => p.toJson()).toList(),
        'pot': pot,
        'macro': macro?.toJson(),
        'seq': seq,
      };

  factory GameState.fromJson(Map<String, dynamic> j) => GameState(
        settings: GameSettings.fromJson(j['settings'] as Map<String, dynamic>),
        players: [
          for (final p in j['players'] as List)
            Player.fromJson(p as Map<String, dynamic>)
        ],
        activeIndex: j['activeIndex'] as int,
        round: j['round'] as int,
        deeds: {
          for (final d in j['deeds'] as List)
            (d as Map<String, dynamic>)['propertyId'] as String:
                Deed.fromJson(d)
        },
        loans: [
          for (final l in j['loans'] as List)
            Loan.fromJson(l as Map<String, dynamic>)
        ],
        ledger: [
          for (final e in j['ledger'] as List)
            LedgerEntry.fromJson(e as Map<String, dynamic>)
        ],
        prompts: [
          for (final p in j['prompts'] as List)
            Prompt.fromJson(p as Map<String, dynamic>)
        ],
        pot: j['pot'] as int,
        macro: j['macro'] == null
            ? null
            : MacroEvent.fromJson(j['macro'] as Map<String, dynamic>),
        seq: j['seq'] as int,
      );
}
