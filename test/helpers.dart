import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:carnet/data/billing.dart';
import 'package:carnet/domain/engine/game_engine.dart';
import 'package:carnet/domain/engine/random_source.dart';
import 'package:carnet/domain/models/board.dart';
import 'package:carnet/domain/models/deed.dart';
import 'package:carnet/domain/models/game_settings.dart';
import 'package:carnet/domain/models/game_state.dart';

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

/// A store that answers only when told to.
class FakeBilling implements Billing {
  FakeBilling({
    this.hasStore = true,
    this.restoresSilently = false,
    this.onBuy,
    this.onRestore,
  });

  @override
  final bool hasStore;
  @override
  final bool restoresSilently;

  /// What the store reports after [buy] / [restore]; null: silence.
  BillingEvent? onBuy;
  BillingEvent? onRestore;
  int restores = 0;

  final _events = StreamController<BillingEvent>.broadcast();

  void emit(BillingEvent e) => _events.add(e);

  @override
  Stream<BillingEvent> get events => _events.stream;
  @override
  Future<String?> price() async => '14,99 lei';
  @override
  Future<void> buy() async {
    if (onBuy != null) emit(onBuy!);
  }

  @override
  Future<void> restore() async {
    restores++;
    if (onRestore != null) emit(onRestore!);
  }

  @override
  void dispose() {}
}
