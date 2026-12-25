/// Stand-ins and helpers shared by the game flow tests.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/app/party_app.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/models/roster.dart';
import 'package:khel_toli/core/services/deck_repository.dart';
import 'package:khel_toli/core/services/providers.dart';
import 'package:khel_toli/core/services/roster_store.dart';
import 'package:khel_toli/core/services/screen_awake.dart';
import 'package:khel_toli/core/services/settings_store.dart';
import 'package:khel_toli/features/roster/roster_controller.dart';
import 'package:material_ui/material_ui.dart';

const names = ['Asha', 'Bilal', 'Chitra'];

class FakeRoster implements RosterStore {
  @override
  Future<Roster> load() async =>
      names.fold<Roster>(Roster(), (r, n) => r.add(n));
  @override
  Future<void> save(Roster roster) async {}
}

class FakeDecks implements DeckRepository {
  const FakeDecks(this.cards);
  final List<WordCard> cards;

  @override
  Future<List<Deck>> loadAll() async => [
    Deck(id: 'd', title: 'Test deck', free: true, cards: cards),
  ];
}

class FakeSettings implements SettingsStore {
  final Map<String, Object?> saved = {};
  @override
  Future<Map<String, dynamic>?> load(String game) async => null;
  @override
  Future<void> save(String game, Map<String, Object?> s) async =>
      saved.addAll(s);
}

class FakeAwake implements ScreenAwake {
  final List<bool> calls = [];
  @override
  Future<void> set({required bool on}) async => calls.add(on);
}

Future<void> tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text));
  await t.pumpAndSettle();
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

/// Gets three players through looking at their words.
Future<void> skipReveal(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    await t.tap(find.byIcon(Icons.touch_app));
    await t.pumpAndSettle();
    await tapText(t, i < 2 ? 'Next player' : 'Start discussion');
  }
}

/// Like [tapText], for something that may need scrolling into view first.
Future<void> tapFar(WidgetTester t, String text) async {
  await t.scrollUntilVisible(
    find.text(text),
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tapText(t, text);
}

/// The whole app on fakes, on a phone-sized screen, with a clock that only
/// moves when told to.
class TestApp {
  TestApp({this.cards = const [WordCard(word: 'Yorker', similar: 'Bouncer')]});

  final List<WordCard> cards;
  final awake = FakeAwake();
  final settings = FakeSettings();
  final tilt = StreamController<double>.broadcast();
  Duration now = Duration.zero;

  Future<void> open(
    WidgetTester t,
    String game, {
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          rosterStoreProvider.overrideWithValue(FakeRoster()),
          deckRepositoryProvider.overrideWithValue(FakeDecks(cards)),
          settingsStoreProvider.overrideWithValue(settings),
          screenAwakeProvider.overrideWithValue(awake),
          randomProvider.overrideWithValue(Random(5)),
          tiltReadingsProvider.overrideWithValue(() => tilt.stream),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const PartyApp(),
      ),
    );
    await t.pumpAndSettle();
    await tapFar(t, game);
  }

  Future<void> pass(WidgetTester t, int seconds) async {
    now += Duration(seconds: seconds);
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
  }
}
