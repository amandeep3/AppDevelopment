import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

final secret = find.textContaining(RegExp('Yorker|Bouncer|imposter'));

/// Plays the reveal, checking the word only shows while held.
/// Returns what each player saw.
Future<Map<String, String>> reveal(WidgetTester t) async {
  final seen = <String, String>{};
  for (final name in names) {
    final last = name == names.last;
    final next = find.widgetWithText(
      FilledButton,
      last ? 'Start discussion' : 'Next player',
    );
    expect(find.text(name), findsOneWidget);
    expect(secret, findsNothing);
    expect(t.widget<FilledButton>(next).onPressed, isNull);
    final hold = await t.startGesture(
      t.getCenter(find.byIcon(Icons.touch_app)),
    );
    await t.pump();
    seen[name] = t.widget<Text>(secret).data!;
    await hold.up();
    await t.pumpAndSettle();
    expect(secret, findsNothing);
    await t.tap(next);
    await t.pumpAndSettle();
  }
  return seen;
}

void main() {
  late TestApp app;

  Future<void> openSetup(WidgetTester t) async {
    app = TestApp();
    await app.open(t, 'Odd One Out');
  }

  testWidgets('twist round: catch the imposter, wrong guess, scores add up', (
    t,
  ) async {
    await openSetup(t);
    expect(find.text('Choose a deck'), findsOneWidget);
    await tapText(t, 'Test deck');
    await tapText(t, 'Start with 3 players');
    expect(app.awake.calls, [true]);

    final seen = await reveal(t);
    expect(seen.values.toSet(), {'Yorker', 'Bouncer'});
    final odd = names.singleWhere(
      (n) => seen.values.where((w) => w == seen[n]).length == 1,
    );

    await tapText(t, 'Pick a player');
    await tapText(t, "It's a tie. Discuss again");
    expect(find.text('3:00'), findsOneWidget);
    await tapText(t, 'Pick a player');
    await tapText(t, odd);
    await tapText(t, 'Pick');
    expect(find.text('$odd is the imposter!'), findsOneWidget);
    expect(find.textContaining('Yorker'), findsNothing);
    await tapText(t, 'Wrong');
    expect(find.textContaining('+1 for everyone else'), findsOneWidget);
    expect(find.widgetWithText(ListTile, odd), findsOneWidget);
    expect(find.text('1'), findsNWidgets(4)); // two ranks and two scores

    await tapText(t, 'Next round');
    expect(find.text('Asha'), findsOneWidget);
    expect(secret, findsNothing);
  });

  testWidgets('classic mode tells one player they have no word', (t) async {
    await openSetup(t);
    await tapText(t, 'Test deck');
    await tapText(t, 'Classic');
    expect(app.settings.saved['mode'], 'classic');
    await tapText(t, 'Start with 3 players');
    final seen = await reveal(t);
    expect(seen.values.where((w) => w == 'Yorker').length, 2);
    expect(seen.values.where((w) => w.contains('no word')).length, 1);
  });

  testWidgets('word hides if the app is interrupted while held', (t) async {
    await openSetup(t);
    await tapText(t, 'Test deck');
    await tapText(t, 'Start with 3 players');
    final hold = await t.startGesture(
      t.getCenter(find.byIcon(Icons.touch_app)),
    );
    await t.pump();
    expect(secret, findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(secret, findsNothing);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await hold.up();
  });

  testWidgets('back asks first, and too few players blocks start', (t) async {
    await openSetup(t);
    await tapText(t, 'Test deck');
    await tapText(t, 'Start with 3 players');
    await t.pageBack();
    await t.pumpAndSettle();
    await tapText(t, 'Keep playing');
    expect(find.text('Pass to'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tapText(t, 'Leave');
    expect(find.text('Start with 3 players'), findsOneWidget);
    expect(app.awake.calls, [true, false]);

    await tapText(t, 'Bilal');
    expect(find.text('Choose at least 3 players'), findsOneWidget);
  });
}
