import 'dart:convert';
import 'dart:io';

import 'package:monopoly_game/domain/engine/game_engine.dart';
import 'package:monopoly_game/domain/engine/random_source.dart';
import 'package:monopoly_game/domain/models/board.dart';
import 'package:monopoly_game/domain/models/deed.dart';
import 'package:monopoly_game/domain/models/game_settings.dart';
import 'package:monopoly_game/domain/models/game_state.dart';

Board loadClassic() => Board.fromJson(
    jsonDecode(File('assets/boards/classic.json').readAsStringSync())
        as Map<String, dynamic>);

final classic = loadClassic();

GameEngine engineWith([List<int> rolls = const []]) =>
    GameEngine(classic, random: ScriptedRandom(rolls));

GameState newGame(GameEngine e,
        {GameMode mode = GameMode.vanilla,
        HouseRules rules = const HouseRules(),
        int players = 3}) =>
    e.newGame(
      names: ['Ana', 'Bogdan', 'Cristi', 'Dana'].take(players).toList(),
      settings: GameSettings(mode: mode, houseRules: rules),
    );

/// Hands deeds to a player without touching cash.
GameState give(GameState s, String playerId, List<String> ids,
    {int houses = 0, bool mortgaged = false}) {
  for (final id in ids) {
    s = s.putDeed(Deed(
        propertyId: id,
        ownerId: playerId,
        houses: houses,
        mortgaged: mortgaged));
  }
  return s;
}

GameState setCash(GameState s, String id, int cash) =>
    s.updatePlayer(id, (p) => p.copyWith(cash: cash));
