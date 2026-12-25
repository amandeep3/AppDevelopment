import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/card_picker.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/models/round_timer.dart';
import 'package:khel_toli/core/models/score_board.dart';

List<WordCard> cards(int n) => [
  for (var i = 0; i < n; i++) WordCard(word: 'w$i', similar: 's$i'),
];

void main() {
  group('CardPicker', () {
    test('deals every card once per pass, with no repeat at the join', () {
      for (var seed = 0; seed < 200; seed++) {
        final picker = CardPicker(cards(4), Random(seed));
        final dealt = [for (var i = 0; i < 12; i++) picker.next().word];
        for (var pass = 0; pass < 3; pass++) {
          expect(dealt.skip(pass * 4).take(4).toSet().length, 4);
        }
        for (var i = 1; i < dealt.length; i++) {
          expect(dealt[i], isNot(dealt[i - 1]), reason: 'seed $seed');
        }
      }
    });

    test('copes with one card and rejects none', () {
      final picker = CardPicker(cards(1), Random(1));
      expect([picker.next().word, picker.next().word], ['w0', 'w0']);
      expect(() => CardPicker([], Random(1)), throwsArgumentError);
    });

    test('a deck carries on where it left off in the next game', () {
      final deck = Deck(id: 'd', title: 'D', free: true, cards: cards(5));
      final pickers = CardPickers(Random(3));
      final dealt = {
        for (var i = 0; i < 5; i++) pickers.forDeck(deck).next().word,
      };
      expect(dealt.length, 5);
    });
  });

  group('RoundTimer', () {
    late Duration now;
    late RoundTimer timer;
    setUp(() {
      now = const Duration(hours: 1);
      timer = RoundTimer(const Duration(seconds: 60), () => now);
    });
    void pass(int ms) => now += Duration(milliseconds: ms);

    test('does not run until started, then stops at zero', () {
      pass(5000);
      expect(timer.secondsLeft, 60);
      timer.start();
      pass(59500);
      expect(timer.secondsLeft, 1);
      expect(timer.isFinished, isFalse);
      pass(9000);
      expect(timer.remaining, Duration.zero);
      expect(timer.isFinished, isTrue);
      expect(timer.isRunning, isFalse);
    });

    test('paused time does not count, and repeat calls are harmless', () {
      timer.start();
      pass(10000);
      timer
        ..start()
        ..pause()
        ..pause();
      pass(500000);
      expect(timer.secondsLeft, 50);
      timer.start();
      pass(20000);
      expect(timer.secondsLeft, 30);
    });
  });

  group('ScoreBoard', () {
    test('ranks by score and shares a rank on ties', () {
      final board = ScoreBoard({1: 'A', 2: 'B', 3: 'C'})
        ..add(3, 2)
        ..add(2, 2);
      expect(board.rows.map((r) => (r.name, r.score, r.rank)), [
        ('B', 2, 1),
        ('C', 2, 1),
        ('A', 0, 3),
      ]);
      expect(() => board.add(9, 1), throwsArgumentError);
    });
  });
}
