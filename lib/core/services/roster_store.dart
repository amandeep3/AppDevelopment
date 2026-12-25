/// Saves and loads the roster on the device. Owns the storage key and format.
/// Does not own naming rules or in-memory state.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player.dart';
import '../models/roster.dart';

abstract interface class RosterStore {
  Future<Roster> load();
  Future<void> save(Roster roster);
}

class PrefsRosterStore implements RosterStore {
  static const String _key = 'roster_v1';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  @override
  Future<Roster> load() async => decodeRoster(await _prefs.getString(_key));

  @override
  Future<void> save(Roster roster) =>
      _prefs.setString(_key, encodeRoster(roster));
}

String encodeRoster(Roster roster) => jsonEncode({
  'nextId': roster.nextId,
  'players': [
    for (final p in roster.players) {'id': p.id, 'name': p.name},
  ],
});

/// Missing or unreadable data gives an empty roster, so the app still opens.
Roster decodeRoster(String? source) {
  if (source == null) return Roster();
  try {
    final json = jsonDecode(source);
    // The first version saved only the list of players.
    final players = json is List ? json : json['players'] as List;
    final nextId = json is List ? 1 : json['nextId'] as int;
    return Roster([
      for (final item in players)
        Player(id: item['id'] as int, name: item['name'] as String),
    ], nextId);
  } on FormatException {
    return Roster();
  } on TypeError {
    return Roster();
  } on NoSuchMethodError {
    return Roster();
  }
}
