/// The rules for one round of Odd One Out: who is the imposter, who sees which
/// word, the order of phases, and the points. Plain Dart.
/// Does not own timing, running totals or anything on screen.
library;

import 'dart:math';

import '../../core/models/deck.dart';
import '../../core/models/player.dart';
import 'imposter_settings.dart';

enum ImposterPhase { reveal, discuss, vote, guess, result }

enum ImposterOutcome { escaped, guessedRight, guessedWrong }

class ImposterRound {
  factory ImposterRound({
    required List<Player> players,
    required WordCard card,
    required ImposterMode mode,
    required Random random,
  }) {
    if (players.length < minPlayers || players.length > maxPlayers) {
      throw ArgumentError.value(players.length, 'players', 'Must be 3 to 15');
    }
    // In twist mode either word can be the common one. Otherwise regular
    // players would learn which words are always the odd ones.
    final swap = mode == ImposterMode.twist && random.nextBool();
    return ImposterRound._(
      players: List.unmodifiable(players),
      imposter: players[random.nextInt(players.length)],
      majorityWord: swap ? card.similar : card.word,
      imposterWord: switch (mode) {
        ImposterMode.classic => null,
        ImposterMode.twist => swap ? card.word : card.similar,
      },
    );
  }

  ImposterRound._({
    required this.players,
    required this.imposter,
    required this.majorityWord,
    required this.imposterWord,
  });

  static const int minPlayers = 3;
  static const int maxPlayers = 15;

  final List<Player> players;
  final Player imposter;
  final String majorityWord;

  /// Null in classic mode.
  final String? imposterWord;

  ImposterPhase _phase = ImposterPhase.reveal;
  int _revealIndex = 0;
  ImposterOutcome? _outcome;

  ImposterPhase get phase => _phase;

  /// Whose turn it is to look, during the reveal.
  Player get revealPlayer => players[_revealIndex];

  bool get isLastReveal => _revealIndex == players.length - 1;

  /// Null until the round reaches its result.
  ImposterOutcome? get outcome => _outcome;

  /// The word this player sees, or null for a classic-mode imposter.
  String? wordFor(Player player) =>
      player.id == imposter.id ? imposterWord : majorityWord;

  void nextReveal() {
    _expect(ImposterPhase.reveal);
    if (isLastReveal) {
      _phase = ImposterPhase.discuss;
    } else {
      _revealIndex++;
    }
  }

  void startVote() {
    _expect(ImposterPhase.discuss);
    _phase = ImposterPhase.vote;
  }

  /// For a tie: talk again, then pick again.
  void discussAgain() {
    _expect(ImposterPhase.vote);
    _phase = ImposterPhase.discuss;
  }

  void pick(Player player) {
    _expect(ImposterPhase.vote);
    if (player.id == imposter.id) {
      _phase = ImposterPhase.guess;
    } else {
      _finish(ImposterOutcome.escaped);
    }
  }

  void judgeGuess({required bool right}) {
    _expect(ImposterPhase.guess);
    _finish(
      right ? ImposterOutcome.guessedRight : ImposterOutcome.guessedWrong,
    );
  }

  /// Points earned this round by player id. Empty until there is a result.
  Map<int, int> get points => switch (_outcome) {
    null => const {},
    ImposterOutcome.guessedWrong => {
      for (final p in players)
        if (p.id != imposter.id) p.id: 1,
    },
    ImposterOutcome.escaped || ImposterOutcome.guessedRight => {imposter.id: 2},
  };

  void _finish(ImposterOutcome outcome) {
    _outcome = outcome;
    _phase = ImposterPhase.result;
  }

  void _expect(ImposterPhase phase) {
    if (_phase != phase) throw StateError('Expected $phase, was $_phase');
  }
}
