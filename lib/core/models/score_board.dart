/// Running totals for a set of players or teams. Owns adding and ranking.
/// Does not own the scoring rules of any game.
library;

class ScoreRow {
  const ScoreRow({
    required this.id,
    required this.name,
    required this.score,
    required this.rank,
  });

  final int id;
  final String name;
  final int score;

  /// 1 for the leader. Equal scores share a rank.
  final int rank;
}

class ScoreBoard {
  ScoreBoard(Map<int, String> namesById)
    : _names = Map.unmodifiable(namesById),
      _scores = {for (final id in namesById.keys) id: 0};

  final Map<int, String> _names;
  final Map<int, int> _scores;

  int scoreOf(int id) => _scores[_known(id)]!;

  void add(int id, int points) => _scores[_known(id)] = scoreOf(id) + points;

  /// Highest score first. Ties keep the order they were entered in.
  List<ScoreRow> get rows {
    final order = _names.keys.toList();
    final ids = [...order]
      ..sort((a, b) {
        final byScore = _scores[b]!.compareTo(_scores[a]!);
        return byScore != 0
            ? byScore
            : order.indexOf(a).compareTo(order.indexOf(b));
      });
    return [
      for (final id in ids)
        ScoreRow(
          id: id,
          name: _names[id]!,
          score: _scores[id]!,
          rank: 1 + _scores.values.where((s) => s > _scores[id]!).length,
        ),
    ];
  }

  int _known(int id) {
    if (!_names.containsKey(id)) {
      throw ArgumentError.value(id, 'id', 'Not on this scoreboard');
    }
    return id;
  }
}
