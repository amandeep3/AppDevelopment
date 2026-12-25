import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/models/player.dart';
import 'package:khel_toli/core/services/tilt_detector.dart';
import 'package:khel_toli/features/forehead/forehead_game.dart';
import 'package:khel_toli/features/forehead/forehead_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

List<Tilt?> feed(TiltDetector d, List<double> zs) => zs.map(d.add).toList();

void main() {
  group('TiltDetector', () {
    test('one tilt counts once until the phone is upright again', () {
      final d = TiltDetector();
      expect(feed(d, [0, -5, -8, -9.8, -6, -8, -4, -9]), [
        null,
        null,
        Tilt.down,
        null,
        null,
        null,
        null,
        null,
      ]);
      expect(feed(d, [-2.9, -7.1]), [null, Tilt.down]);
    });

    test('up is a pass, and swinging past upright re-arms', () {
      final d = TiltDetector();
      expect(feed(d, [0, 8, 1, -8]), [null, Tilt.up, null, Tilt.down]);
    });

    test('exactly 7 does not trigger and exactly 3 does not re-arm', () {
      final d = TiltDetector();
      expect(feed(d, [0, 7, -7, 7.1, 3, 8]), [
        null,
        null,
        null,
        Tilt.up,
        null,
        null,
      ]);
    });

    test('a phone lying flat at the start does not count', () {
      final d = TiltDetector();
      expect(feed(d, [9.8, 9.8, -9.8]), [null, null, null]);
      expect(feed(d, [0, -9.8]), [null, Tilt.down]);
    });
  });

  test('players take turns, and the group can choose out of order', () {
    const a = Player(id: 1, name: 'A');
    const b = Player(id: 2, name: 'B');
    const c = Player(id: 3, name: 'C');
    final game = ForeheadGame([a, b, c])..finishRound(4);
    expect(game.player, b);
    game
      ..choose(c)
      ..finishRound(2);
    expect(game.player, a);
    expect([1, 2, 3].map(game.board.scoreOf), [4, 0, 2]);
    expect(
      () => game.choose(const Player(id: 9, name: 'X')),
      throwsArgumentError,
    );
    expect(() => ForeheadGame([]), throwsArgumentError);
  });

  test('settings allow 30, 60 and 90 seconds only', () {
    final s = ForeheadSettings();
    expect(s.roundSeconds, 60);
    expect(() => s.roundSeconds = 45, throwsArgumentError);
    s.roundSeconds = 90;
    expect(ForeheadSettings.fromJson(s.toJson()).roundSeconds, 90);
    expect(ForeheadSettings.fromJson({'seconds': 1}).roundSeconds, 60);
  });

  testWidgets('a round by tilt and by button, then the result', (t) async {
    final orientations = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          orientations.add((call.arguments as List).first);
        }
        return null;
      },
    );
    final app = TestApp(
      cards: [
        for (var i = 0; i < 9; i++) WordCard(word: 'Word $i', similar: 's$i'),
      ],
    );
    Future<void> tilt(double z) async {
      app.tilt.add(z);
      await t.pump();
      await t.pump();
    }

    await app.open(t, 'Forehead Guess');
    await tapText(t, 'Test deck');
    await tapText(t, 'Start');
    await tapText(t, 'Start for Asha');
    expect(orientations.last, 'DeviceOrientation.landscapeLeft');
    expect(find.text('3'), findsOneWidget);

    // The rest of the round is on a small phone held sideways.
    t.view.physicalSize = const Size(640, 320);
    await app.pass(t, 3);
    expect(find.textContaining('Word '), findsOneWidget);

    await tilt(-9.8); // Not upright yet, so ignored.
    await tilt(0);
    await tilt(-9.8); // Correct.
    await tilt(-9.8); // Same tilt.
    await tilt(0);
    await tilt(9.8); // Pass.
    await tilt(0);
    await tapText(t, 'Correct');

    await t.tap(find.byTooltip('Pause'));
    await t.pump();
    await tilt(-9.8); // Paused, so ignored.
    await tilt(0);
    expect(find.text('Paused'), findsOneWidget);
    await t.tap(find.byTooltip('Resume'));

    await app.pass(t, 60);
    t.view.physicalSize = const Size(412, 915);
    await t.pumpAndSettle();
    expect(orientations.last, 'DeviceOrientation.portraitUp');
    expect(find.text('Asha got 2!'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.byIcon(Icons.redo), findsOneWidget);

    await tapText(t, 'Next round');
    expect(find.text('Start for Bilal'), findsOneWidget);
    await tapText(t, 'Chitra');
    expect(find.text('Start for Chitra'), findsOneWidget);
  });
}
