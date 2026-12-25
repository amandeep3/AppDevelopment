import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  Future<TestApp> startTurn(WidgetTester t) async {
    final app = TestApp();
    await app.open(t, 'Act It Out');
    await tapText(t, 'Test deck');
    await tapText(t, 'Start');
    await tapText(t, 'Start turn');
    return app;
  }

  List<Object?> recordBuzzes(WidgetTester t) {
    final buzzes = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
        return null;
      },
    );
    return buzzes;
  }

  testWidgets('the clock stops while the leave question is open', (t) async {
    final app = await startTurn(t);
    await t.pageBack();
    await t.pumpAndSettle();
    await app.pass(t, 20);
    await tapText(t, 'Keep playing');
    expect(find.text('1:00'), findsOneWidget);
    await app.pass(t, 5);
    expect(find.text('0:55'), findsOneWidget);
  });

  testWidgets('a clock paused by hand stays paused after the question', (
    t,
  ) async {
    final app = await startTurn(t);
    await t.tap(find.byTooltip('Pause'));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await tapText(t, 'Keep playing');
    await app.pass(t, 20);
    expect(find.text('1:00'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('Act It Out buzzes three times when time is up', (t) async {
    final buzzes = recordBuzzes(t);
    final app = await startTurn(t);
    buzzes.clear();
    await app.pass(t, 60);
    await t.pump(const Duration(seconds: 1));
    expect(buzzes.length, 3);
  });

  testWidgets('the discussion buzzes three times when time is up', (t) async {
    final buzzes = recordBuzzes(t);
    final app = TestApp();
    await app.open(t, 'Odd One Out');
    await tapText(t, 'Test deck');
    await tapText(t, 'Start with 3 players');
    await skipReveal(t);
    buzzes.clear();
    await app.pass(t, 180);
    await t.pump(const Duration(seconds: 1));
    expect(find.text("Time's up!"), findsOneWidget);
    expect(buzzes.length, 3);
  });

  testWidgets('the time bar empties as time runs out', (t) async {
    final app = await startTurn(t);
    double width() => t
        .getSize(
          find.descendant(
            of: find.byType(FractionallySizedBox),
            matching: find.byType(ColoredBox),
          ),
        )
        .width;
    final full = width();
    await app.pass(t, 30);
    expect(width(), closeTo(full / 2, 1));
  });

  testWidgets('reduced motion skips straight to the end state', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final app = await startTurn(t);
    await tapText(t, 'Correct');
    await app.pass(t, 60);
    expect(find.text("Time's up! +1"), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
  });
}
