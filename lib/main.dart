import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/board_repository.dart';
import 'data/game_storage.dart';
import 'state/game_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final board = await const BoardRepository().load();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [
      boardProvider.overrideWithValue(board),
      storageProvider.overrideWithValue(GameStorage(prefs)),
    ],
    child: const MonopolyApp(),
  ));
}
