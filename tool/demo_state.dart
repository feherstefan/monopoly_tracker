// Prints a mid-game Romanian Mode state as JSON, for screenshots and demos.
//   dart run tool/demo_state.dart [undo|audit] > demo.json
//   undo:  the last move (Ana passes GO) can be undone, to show STORNO.
//   audit: ANAF is at Ana's door with a pending fine.
import 'dart:convert';
import 'dart:io';

import 'package:monopoly_game/domain/engine/game_engine.dart';
import 'package:monopoly_game/domain/engine/random_source.dart';
import 'package:monopoly_game/domain/models/board.dart';
import 'package:monopoly_game/domain/models/game_settings.dart';
import 'package:monopoly_game/domain/models/macro_event.dart';

void main(List<String> args) {
  final board = Board.fromJson(
      jsonDecode(File('assets/boards/classic.json').readAsStringSync())
          as Map<String, dynamic>);
  // Every draw lands outside the 15% dosar window; audits pick seat 0.
  final e = GameEngine(board, random: ScriptedRandom(List.filled(64, 99)));
  var s = e.newGame(
    names: ['Ana', 'Bogdan', 'Cristi', 'Dana'],
    settings: const GameSettings(
        mode: GameMode.romanian, houseRules: HouseRules(freeParkingPot: true)),
  );
  s = e.buyProperty(s, 'p0', 'kentuckyave');
  s = e.buyProperty(s, 'p0', 'indianaave');
  s = e.buyProperty(s, 'p0', 'illinoisave');
  s = e.buyProperty(s, 'p1', 'boardwalk');
  s = e.buyProperty(s, 'p1', 'parkplace');
  s = e.buyProperty(s, 'p2', 'readingrailroad');
  s = e.buyProperty(s, 'p3', 'orientalave');
  s = e.mortgage(s, 'p3', 'orientalave');
  s = e.build(s, 'p0', 'kentuckyave');
  s = e.romanian.buildFaraFactura(s, 'p0', 'indianaave');
  s = e.romanian.takeCamatarLoan(s, 'p3', 300);
  s = e.collectGo(s, 'p0');
  s = e.payTax(s, 'p2', 200);
  s = e.payRent(s, 'p2', 'kentuckyave');
  s = e.romanian.resolveTax(s, s.prompts.single.id, declare: false);
  s = e.payRent(s, 'p3', 'readingrailroad');
  s = e.romanian.resolveTax(s, s.prompts.single.id, declare: true);
  s = s.copyWith(
    round: 7,
    macro: const MacroEvent(
        type: MacroEventType.inflation, startRound: 7, endRound: 8),
  );
  final undo = [];
  if (args.contains('undo')) {
    undo.add(s.toJson());
    s = e.collectGo(s, 'p0');
  }
  if (args.contains('audit')) {
    // A roll of 0 on the risk-weighted audit lands on the first seat, Ana.
    s = GameEngine(board, random: ScriptedRandom([0])).romanian.runAudit(s);
  }
  stdout.write(jsonEncode({'state': s.toJson(), 'undo': undo}));
}
