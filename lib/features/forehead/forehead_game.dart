/// The rules between rounds of Forehead Guess: who guesses next, and the
/// session scores. Plain Dart. Does not own the words, the clock or tilting.
library;

import '../../core/models/player.dart';
import '../../core/models/score_board.dart';

class ForeheadGame {
  ForeheadGame(List<Player> players)
    : players = List.unmodifiable(players),
      board = ScoreBoard({for (final p in players) p.id: p.name}) {
    if (players.isEmpty) throw ArgumentError.value(players, 'players', 'Empty');
  }

  final List<Player> players;
  final ScoreBoard board;
  int _current = 0;

  Player get player => players[_current];

  /// Lets the group change who guesses next.
  void choose(Player player) {
    final index = players.indexOf(player);
    if (index < 0) throw ArgumentError.value(player, 'player', 'Not playing');
    _current = index;
  }

  /// Banks the round for the current player and lines up the next one.
  void finishRound(int points) {
    board.add(player.id, points);
    _current = (_current + 1) % players.length;
  }
}
