/// The rules of Act It Out: whose turn it is, when the game ends and the
/// running scores. Plain Dart. Does not own the words, the clock or the screen.
library;

import '../../core/models/player.dart';
import '../../core/models/score_board.dart';
import '../../core/models/team.dart';

class CharadesGame {
  CharadesGame({required List<Team> teams, required this.rounds})
    : teams = List.unmodifiable(teams),
      board = ScoreBoard({for (final t in teams) t.id: t.name}) {
    if (teams.isEmpty) throw ArgumentError.value(teams, 'teams', 'Empty');
    RangeError.checkNotNegative(rounds - 1, 'rounds');
  }

  final List<Team> teams;
  final int rounds;
  final ScoreBoard board;
  int _turnsDone = 0;

  bool get isOver => _turnsDone == teams.length * rounds;

  /// Counted from 1. Stays on the last round once the game is over.
  int get round => isOver ? rounds : _turnsDone ~/ teams.length + 1;

  Team get team => teams[_turnsDone % teams.length];

  /// Null when the team has no named players.
  Player? get actor => team.actorFor(_turnsDone ~/ teams.length);

  /// Banks the current team's points and moves to the next turn.
  void finishTurn(int points) {
    if (isOver) throw StateError('The game is over');
    board.add(team.id, points);
    _turnsDone++;
  }

  /// Every team on the top score.
  List<String> get leaders => [
    for (final row in board.rows)
      if (row.rank == 1) row.name,
  ];
}
