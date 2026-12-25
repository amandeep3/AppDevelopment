/// One player's timed run through words, as used by Act It Out and Forehead
/// Guess. Owns the current word and what was got or passed.
/// Does not own the clock, the deck or running totals.
library;

class WordResult {
  const WordResult(this.word, {required this.guessed});

  final String word;
  final bool guessed;
}

class WordTurn {
  WordTurn(this._nextWord) : _word = _nextWord();

  final String Function() _nextWord;
  final List<WordResult> _results = [];
  String _word;
  bool _ended = false;

  String get word => _word;
  bool get ended => _ended;
  List<WordResult> get results => List.unmodifiable(_results);

  /// One point per guessed word. Passing costs nothing.
  int get score => _results.where((r) => r.guessed).length;

  void correct() => _record(guessed: true);

  void pass() => _record(guessed: false);

  /// The word on screen when time runs out counts as neither.
  void end() => _ended = true;

  void _record({required bool guessed}) {
    if (_ended) return;
    _results.add(WordResult(_word, guessed: guessed));
    _word = _nextWord();
  }
}
