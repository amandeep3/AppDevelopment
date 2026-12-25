/// Walks every game on a very small phone with enlarged text. Flutter fails
/// a test by itself when anything overflows the screen.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/widgets/deck_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const small = Size(320, 568);
const longWord = 'Dilwale Dulhania Le Jayenge';

void main() {
  late TestApp app;
  Future<void> open(WidgetTester t, String game) async {
    app = TestApp(
      cards: const [WordCard(word: longWord, similar: '$longWord 2')],
    );
    await app.open(t, game, size: small, textScale: 1.5);
    await tapFar(t, 'Test deck');
  }

  testWidgets('Odd One Out fits', (t) async {
    await open(t, 'Odd One Out');
    await tapText(t, 'Start with 3 players');
    for (var i = 0; i < 3; i++) {
      final hold = await t.startGesture(
        t.getCenter(find.byIcon(Icons.touch_app)),
      );
      await t.pump();
      expect(find.textContaining(longWord), findsOneWidget);
      await hold.up();
      await t.pumpAndSettle();
      await tapText(t, i < 2 ? 'Next player' : 'Start discussion');
    }
    await tapText(t, 'Pick a player');
  });

  testWidgets('Odd One Out guess screen fits', (t) async {
    for (final name in names) {
      await open(t, 'Odd One Out');
      await tapText(t, 'Start with 3 players');
      for (var i = 0; i < 3; i++) {
        await t.tap(find.byIcon(Icons.touch_app));
        await t.pumpAndSettle();
        await tapText(t, i < 2 ? 'Next player' : 'Start discussion');
      }
      await tapText(t, 'Pick a player');
      await tapFar(t, name);
      await tapText(t, 'Pick');
      if (find.text('Right').evaluate().isNotEmpty) return;
      await t.pumpWidget(const SizedBox());
    }
    fail('The seeded game never reached the guess screen');
  });

  testWidgets('Act It Out fits', (t) async {
    await open(t, 'Act It Out');
    await tapText(t, 'Start');
    await tapText(t, 'Start turn');
    await tapText(t, 'Correct');
    await app.pass(t, 60);
    expect(find.text('Next turn'), findsOneWidget);
  });

  for (final game in ['Odd One Out', 'Act It Out', 'Forehead Guess']) {
    testWidgets('$game explains its rules', (t) async {
      await TestApp().open(t, game, size: small, textScale: 1.5);
      await tapText(t, 'How to play');
      expect(find.text('Scoring'), findsOneWidget);
      await tapText(t, 'Got it');
      expect(find.text('Scoring'), findsNothing);
    });
  }

  testWidgets('pages do not stretch across a tablet', (t) async {
    await TestApp().open(t, 'Act It Out', size: const Size(1280, 800));
    expect(t.getSize(find.byType(DeckPicker)).width, lessThanOrEqualTo(600));
  });

  testWidgets('Forehead Guess fits sideways', (t) async {
    await open(t, 'Forehead Guess');
    await tapText(t, 'Start');
    t.view.physicalSize = small.flipped;
    await tapText(t, 'Start for Asha');
    await app.pass(t, 3);
    await tapText(t, 'Correct');
    // The app turns the phone upright again when the round ends.
    t.view.physicalSize = small;
    await app.pass(t, 60);
    expect(find.text('Asha got 1!'), findsOneWidget);
  });
}
