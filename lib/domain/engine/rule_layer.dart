import '../models/game_state.dart';

/// A set of mechanics stacked on top of the Vanilla engine.
///
/// The core engine fires these hooks at fixed points; a layer reacts by
/// returning a new state (charging interest, raising prompts, ...).
/// Romanian Mode is one layer, and a future mode is another, so Vanilla
/// never learns about ANAF.
abstract class RuleLayer {
  const RuleLayer();

  /// [ownerId] just collected [rent] on [propertyId].
  GameState onRentCollected(
          GameState s, String ownerId, int rent, String? propertyId) =>
      s;

  /// [playerId] just bought [propertyId] (directly or at auction).
  GameState onPropertyAcquired(
          GameState s, String playerId, String propertyId) =>
      s;

  /// [playerId] just built a hotel on [propertyId].
  GameState onHotelBuilt(GameState s, String playerId, String propertyId) => s;

  /// [playerId]'s turn just began.
  GameState onTurnStart(GameState s, String playerId) => s;

  /// [endedRound] just finished; `s.round` is already the next round.
  GameState onRoundEnd(GameState s, int endedRound) => s;
}
