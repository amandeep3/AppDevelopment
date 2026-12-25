import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/models/player.dart';
import 'package:khel_toli/features/imposter/imposter_round.dart';
import 'package:khel_toli/features/imposter/imposter_settings.dart';

const card = WordCard(word: 'Yorker', similar: 'Bouncer');

List<Player> group(int n) => [
  for (var i = 1; i <= n; i++) Player(id: i, name: 'P$i'),
];

ImposterRound round({
  int players = 4,
  ImposterMode mode = ImposterMode.twist,
  int seed = 1,
}) => ImposterRound(
  players: group(players),
  card: card,
  mode: mode,
  random: Random(seed),
);

ImposterRound atVote() {
  final r = round();
  while (r.phase == ImposterPhase.reveal) {
    r.nextReveal();
  }
  return r..startVote();
}

void main() {
  test('allows 3 to 15 players only', () {
    expect(() => round(players: 2), throwsArgumentError);
    expect(() => round(players: 16), throwsArgumentError);
    expect(round(players: 3).players.length, 3);
    expect(round(players: 15).players.length, 15);
  });

  test('twist: exactly one player has the other word', () {
    for (var seed = 0; seed < 100; seed++) {
      final r = round(seed: seed);
      final words = r.players.map(r.wordFor).toList();
      expect(words.where((w) => w == r.majorityWord).length, 3);
      expect(r.wordFor(r.imposter), r.imposterWord);
      expect({r.majorityWord, r.imposterWord}, {'Yorker', 'Bouncer'});
    }
  });

  test('classic: only the imposter has no word', () {
    for (var seed = 0; seed < 100; seed++) {
      final r = round(mode: ImposterMode.classic, seed: seed);
      expect(r.wordFor(r.imposter), isNull);
      expect(r.players.where((p) => r.wordFor(p) == 'Yorker').length, 3);
    }
  });

  test('over many rounds everyone is imposter and both words lead', () {
    final rounds = [for (var s = 0; s < 400; s++) round(seed: s)];
    for (final p in group(4)) {
      final times = rounds.where((r) => r.imposter == p).length;
      expect(times, inInclusiveRange(60, 140), reason: p.name);
    }
    final yorker = rounds.where((r) => r.majorityWord == 'Yorker').length;
    expect(yorker, inInclusiveRange(150, 250));
  });

  test('every player is shown a word once, in order', () {
    final r = round();
    final seen = <int>[];
    while (r.phase == ImposterPhase.reveal) {
      seen.add(r.revealPlayer.id);
      r.nextReveal();
    }
    expect(seen, [1, 2, 3, 4]);
    expect(r.phase, ImposterPhase.discuss);
  });

  test('a tie goes back to discussion and can be voted again', () {
    final r = atVote()..discussAgain();
    expect(r.phase, ImposterPhase.discuss);
    expect((r..startVote()).phase, ImposterPhase.vote);
    expect(r.points, isEmpty);
  });

  test('picking the wrong player gives the imposter 2', () {
    final r = atVote();
    r.pick(r.players.firstWhere((p) => p != r.imposter));
    expect(r.outcome, ImposterOutcome.escaped);
    expect(r.points, {r.imposter.id: 2});
  });

  test('caught and right gives the imposter 2', () {
    final r = atVote();
    r.pick(r.imposter);
    expect(r.phase, ImposterPhase.guess);
    expect(r.points, isEmpty);
    r.judgeGuess(right: true);
    expect(r.points, {r.imposter.id: 2});
  });

  test('caught and wrong gives everyone else 1', () {
    final r = atVote();
    r
      ..pick(r.imposter)
      ..judgeGuess(right: false);
    expect(r.points, {
      for (final p in r.players)
        if (p != r.imposter) p.id: 1,
    });
  });

  test('steps out of order are rejected', () {
    expect(round().startVote, throwsStateError);
    expect(() => round().pick(group(4).first), throwsStateError);
    expect(() => atVote().judgeGuess(right: true), throwsStateError);
  });

  test('settings check their range and survive bad saved data', () {
    final s = ImposterSettings();
    expect((s.mode, s.discussionMinutes), (ImposterMode.twist, 3));
    expect(() => s.discussionMinutes = 0, throwsRangeError);
    expect(() => s.discussionMinutes = 11, throwsRangeError);
    s
      ..mode = ImposterMode.classic
      ..discussionMinutes = 5;
    final copy = ImposterSettings.fromJson(s.toJson());
    expect((copy.mode, copy.discussionMinutes), (ImposterMode.classic, 5));
    final bad = ImposterSettings.fromJson({'mode': 7, 'minutes': 99});
    expect((bad.mode, bad.discussionMinutes), (ImposterMode.twist, 3));
  });
}
