import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/models/round_timer.dart';
import 'package:khel_toli/core/services/deck_repository.dart';
import 'package:khel_toli/core/services/providers.dart';
import 'package:khel_toli/core/widgets/countdown_view.dart';
import 'package:khel_toli/core/widgets/deck_picker.dart';
import 'package:material_ui/material_ui.dart';

class FakeDecks implements DeckRepository {
  @override
  Future<List<Deck>> loadAll() async => [
    for (final free in [true, false])
      Deck(
        id: free ? 'open' : 'shut',
        title: free ? 'Open deck' : 'Shut deck',
        free: free,
        cards: const [WordCard(word: 'a', similar: 'b')],
      ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled decks have the agreed sizes and no repeated words', () async {
    final decks = await AssetDeckRepository(rootBundle).loadAll();
    expect(
      {for (final d in decks) d.id: (d.free, d.cards.length)},
      {
        'bollywood': (true, 50),
        'cricket': (true, 50),
        'street_food': (true, 50),
        'office': (true, 50),
        'shaadi': (false, 20),
        'nineties': (false, 20),
      },
    );
    for (final deck in decks) {
      final words = deck.cards.map((c) => c.word.toLowerCase()).toSet();
      expect(words.length, deck.cards.length, reason: deck.id);
    }
  });

  test('bad deck data is rejected', () {
    Map<String, dynamic> deck(Object? cards) => {
      'id': 'x',
      'title': 'X',
      'free': true,
      'cards': cards,
    };
    for (final bad in [
      null,
      [],
      [
        {'word': 'a'},
      ],
      [
        {'word': 'a', 'similar': 'a'},
      ],
    ]) {
      expect(() => Deck.fromJson(deck(bad)), throwsFormatException);
    }
  });

  testWidgets('open decks select, locked decks say coming soon', (t) async {
    final picked = <String>[];
    await t.pumpWidget(
      ProviderScope(
        overrides: [deckRepositoryProvider.overrideWithValue(FakeDecks())],
        child: MaterialApp(
          home: Scaffold(
            body: DeckPicker(
              selectedId: null,
              onSelected: (d) => picked.add(d.id),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Shut deck'));
    await t.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);
    expect(picked, isEmpty);
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    await t.tap(find.text('Open deck'));
    expect(picked, ['open']);
  });

  testWidgets('countdown pauses in the background, then finishes once', (
    t,
  ) async {
    var now = Duration.zero;
    var finished = 0;
    Future<void> pass(int seconds) async {
      now += Duration(seconds: seconds);
      await t.pump(const Duration(milliseconds: 100));
    }

    await t.pumpWidget(
      MaterialApp(
        home: CountdownView(
          timer: RoundTimer(const Duration(seconds: 90), () => now),
          onFinished: () => finished++,
        ),
      ),
    );
    await pass(10);
    expect(find.text('1:20'), findsOneWidget);

    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await pass(300);
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
    expect(find.text('1:20'), findsOneWidget);

    await t.tap(find.text('Resume'));
    await pass(80);
    await pass(5);
    expect(find.text("Time's up!"), findsOneWidget);
    expect(finished, 1);
  });
}
