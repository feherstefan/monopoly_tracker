import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../domain/models/board.dart';

/// Loads board definitions shipped in `assets/boards/`.
class BoardRepository {
  const BoardRepository();

  Future<Board> load([String id = 'classic']) async {
    final raw = await rootBundle.loadString('assets/boards/$id.json');
    return Board.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Carnet's own street names, keyed by property id.
  Future<Map<String, String>> loadCarnetNames() async {
    final raw = await rootBundle.loadString('assets/boards/carnet-names.json');
    return Map<String, String>.from(jsonDecode(raw) as Map);
  }
}
