import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/board_repository.dart';
import 'data/game_storage.dart';
import 'state/game_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const repo = BoardRepository();
  final classic = await repo.load();
  final carnet = classic.renamed(await repo.loadCarnetNames());
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [
      boardVariantsProvider
          .overrideWithValue((carnet: carnet, classic: classic)),
      storageProvider.overrideWithValue(GameStorage(prefs)),
    ],
    child: const CarnetApp(),
  ));
}
