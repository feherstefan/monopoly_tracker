import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/game_state.dart';

/// Persists the current game and its undo history on the device.
class GameStorage {
  GameStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _gameKey = 'game.v1';
  static const _localeKey = 'locale';
  static const _classicNamesKey = 'classicStreetNames';
  static const _plusOwnedKey = 'plus.owned';
  static const _plusTrialUsedKey = 'plus.trialUsed';

  /// Undo history kept across restarts. In-memory history is longer.
  static const persistedUndoDepth = 40;

  ({GameState state, List<GameState> undo})? loadGame() {
    final raw = _prefs.getString(_gameKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (
        state: GameState.fromJson(j['state'] as Map<String, dynamic>),
        undo: [
          for (final u in j['undo'] as List)
            GameState.fromJson(u as Map<String, dynamic>)
        ],
      );
    } catch (_) {
      // A save from an incompatible build: start fresh rather than crash.
      return null;
    }
  }

  Future<void> saveGame(GameState state, List<GameState> undo) {
    final tail = undo.length > persistedUndoDepth
        ? undo.sublist(undo.length - persistedUndoDepth)
        : undo;
    return _prefs.setString(
      _gameKey,
      jsonEncode({
        'state': state.toJson(),
        'undo': [for (final u in tail) u.toJson()],
      }),
    );
  }

  Future<void> clearGame() => _prefs.remove(_gameKey);

  bool loadClassicNames() => _prefs.getBool(_classicNamesKey) ?? false;
  Future<void> saveClassicNames(bool value) =>
      _prefs.setBool(_classicNamesKey, value);

  /// Carnet Plus, as last confirmed by the store on this device.
  bool loadPlusOwned() => _prefs.getBool(_plusOwnedKey) ?? false;
  Future<void> savePlusOwned(bool value) =>
      _prefs.setBool(_plusOwnedKey, value);

  /// Whether the free Romanian Mode game has been played on this device.
  bool loadPlusTrialUsed() => _prefs.getBool(_plusTrialUsedKey) ?? false;
  Future<void> savePlusTrialUsed() => _prefs.setBool(_plusTrialUsedKey, true);

  String? loadLocale() => _prefs.getString(_localeKey);
  Future<void> saveLocale(String? code) => code == null
      ? _prefs.remove(_localeKey)
      : _prefs.setString(_localeKey, code);
}
