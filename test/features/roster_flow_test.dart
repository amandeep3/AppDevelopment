import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:khel_toli/app/party_app.dart';
import 'package:khel_toli/core/models/roster.dart';
import 'package:khel_toli/core/services/roster_store.dart';
import 'package:khel_toli/features/roster/roster_controller.dart';

class FakeRosterStore implements RosterStore {
  FakeRosterStore([Roster? initial]) : saved = initial ?? Roster();

  Roster saved;
  bool failSaves = false;

  @override
  Future<Roster> load() async => saved;

  @override
  Future<void> save(Roster roster) async {
    if (failSaves) throw Exception('disk full');
    saved = roster;
  }
}

Future<void> openRoster(WidgetTester tester, RosterStore store) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [rosterStoreProvider.overrideWithValue(store)],
      child: const PartyApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Players'));
  await tester.pumpAndSettle();
}

Future<void> submitName(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField), name);
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds a player, saves it and blocks a duplicate', (tester) async {
    final store = FakeRosterStore();
    await openRoster(tester, store);

    await tester.tap(find.text('Add player'));
    await tester.pumpAndSettle();
    await submitName(tester, 'Asha');
    expect(find.text('Asha'), findsOneWidget);
    expect(store.saved.players.single.name, 'Asha');

    await tester.tap(find.text('Add player'));
    await tester.pumpAndSettle();
    await submitName(tester, 'asha');
    expect(find.text('asha is already in the list'), findsOneWidget);
    expect(store.saved.players.length, 1);
  });

  testWidgets('adds several players without closing the box', (tester) async {
    final store = FakeRosterStore();
    await openRoster(tester, store);
    await tester.tap(find.text('Add player'));
    await tester.pumpAndSettle();

    for (final name in ['Asha', 'Bilal']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.text('Add another'));
      await tester.pumpAndSettle();
      expect(find.text('Added $name'), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), 'asha');
    await tester.tap(find.text('Add another'));
    await tester.pumpAndSettle();
    expect(find.text('asha is already in the list'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(store.saved.players.map((p) => p.name), ['Asha', 'Bilal']);
  });

  testWidgets('loads, renames and removes a saved player', (tester) async {
    final store = FakeRosterStore(Roster().add('Asha').add('Bilal'));
    await openRoster(tester, store);

    await tester.tap(find.byTooltip('Edit Asha'));
    await tester.pumpAndSettle();
    await submitName(tester, 'Anu');
    expect(store.saved.players.map((p) => p.name), ['Anu', 'Bilal']);

    await tester.tap(find.byTooltip('Remove Bilal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Bilal'), findsNothing);
    expect(store.saved.players.single.name, 'Anu');
  });

  testWidgets('says so when a change cannot be saved', (tester) async {
    final store = FakeRosterStore()..failSaves = true;
    await openRoster(tester, store);
    await tester.tap(find.text('Add player'));
    await tester.pumpAndSettle();
    await submitName(tester, 'Asha');
    expect(find.text('Could not save this change.'), findsOneWidget);
  });
}
