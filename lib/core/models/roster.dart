/// The immutable list of players. Owns naming rules (no empty, overlong or
/// duplicate names) and id assignment. Does not own storage or UI.
library;

import 'dart:math';

import '../../app/constants.dart';
import 'player.dart';

class Roster {
  Roster([Iterable<Player> players = const [], int nextId = 1])
    : players = List.unmodifiable(players),
      nextId = players.fold(nextId, (next, p) => max(next, p.id + 1));

  final List<Player> players;

  /// The id the next new player gets. Never goes back, so a new player cannot
  /// be mistaken for one who was removed.
  final int nextId;

  /// Returns a message to show the user, or null if [rawName] is allowed.
  /// Pass [editingId] when renaming, so a player can keep their own name.
  String? validateName(String rawName, {int? editingId}) {
    final name = _clean(rawName);
    if (name.isEmpty) return 'Enter a name';
    if (name.length > maxPlayerNameLength) {
      return 'Use $maxPlayerNameLength characters or fewer';
    }
    final key = name.toLowerCase();
    final taken = players.any(
      (p) => p.id != editingId && p.name.toLowerCase() == key,
    );
    return taken ? '$name is already in the list' : null;
  }

  Roster add(String rawName) {
    _check(rawName);
    return Roster([...players, Player(id: nextId, name: _clean(rawName))]);
  }

  Roster rename(int id, String rawName) {
    _check(rawName, editingId: id);
    return Roster([
      for (final p in players)
        p.id == id ? Player(id: id, name: _clean(rawName)) : p,
    ], nextId);
  }

  Roster remove(int id) => Roster(players.where((p) => p.id != id), nextId);

  void _check(String rawName, {int? editingId}) {
    final problem = validateName(rawName, editingId: editingId);
    if (problem != null) throw ArgumentError.value(rawName, 'name', problem);
  }

  static String _clean(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');
}
