/// Saves each game's settings on the device, one entry per game.
/// Does not own what the settings mean or their defaults.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class SettingsStore {
  /// Returns null if nothing readable is saved for [game].
  Future<Map<String, dynamic>?> load(String game);
  Future<void> save(String game, Map<String, Object?> settings);
}

class PrefsSettingsStore implements SettingsStore {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  @override
  Future<Map<String, dynamic>?> load(String game) async {
    final source = await _prefs.getString(_key(game));
    if (source == null) return null;
    try {
      final json = jsonDecode(source);
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(String game, Map<String, Object?> settings) =>
      _prefs.setString(_key(game), jsonEncode(settings));

  static String _key(String game) => 'settings_${game}_v1';
}
