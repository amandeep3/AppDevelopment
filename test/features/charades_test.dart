import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/deck.dart';
import 'package:khel_toli/core/models/player.dart';
import 'package:khel_toli/core/models/team.dart';
import 'package:khel_toli/core/models/word_turn.dart';
import 'package:khel_toli/features/charades/charades_game.dart';
import 'package:khel_toli/features/charades/charades_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

List<Player> players(int n) => [
  for (var i = 0; i < n; i++) Player(id: i, name: 'P$i'),
];

void main() {
  test('a turn scores guesses only and ignores taps after the end', () {
    var n = 0;
    final turn = WordTurn(() => 'w${n++}')
      ..correct()
      ..pass()
      ..correct()
      ..end()
      ..correct();
    expect(turn.score, 2);
    expect(turn.results.map((r) => (r.word, r.guessed)), [
      ('w0', true),
      ('w1', false),
      ('w2', true),
    ]);
  });

  test('teams differ in size by one at most and lose nobody', () {
    for (var n = 0; n <= 15; n++) {
      for (var count = 1; count <= 4; count++) {
        final sizes = splitIntoTeams(
          players(n),
          count,
        ).map((t) => t.members.length).toList();
        expect(sizes.length, count);
        expect(sizes.fold(0, (a, b) => a + b), n);
        expect(sizes.first - sizes.last, lessThanOrEqualTo(1));
      }
    }
  });

  test('teams alternate, actors rotate and the game ends on time', () {
    final game = CharadesGame(teams: splitIntoTeams(players(5), 2), rounds: 3);
    final order = <(int, String, String?)>[];
    while (!game.isOver) {
      order.add((game.round, game.team.name, game.actor?.name));
      game.finishTurn(game.team.id == 0 ? 2 : 1);
    }
    expect(order, [
      (1, 'Team 1', 'P0'),
      (1, 'Team 2', 'P1'),
      (2, 'Team 1', 'P2'),
      (2, 'Team 2', 'P3'),
      (3, 'Team 1', 'P4'),
      (3, 'Team 2', 'P1'),
    ]);
    expect(game.board.scoreOf(0), 6);
    expect(game.leaders, ['Team 1']);
    expect(() => game.finishTurn(1), throwsStateError);
  });

  test('a tie names every leader, and nameless teams can play', () {
    final game = CharadesGame(teams: splitIntoTeams([], 3), rounds: 1);
    expect(game.actor, isNull);
    game
      ..finishTurn(2)
      ..finishTurn(0)
      ..finishTurn(2);
    expect(game.leaders, ['Team 1', 'Team 3']);
  });

  test('settings check their range and survive bad saved data', () {
    final s = CharadesSettings();
    expect(() => s.teamCount = 5, throwsRangeError);
    expect(() => s.turnSeconds = 5, throwsRangeError);
    expect(() => s.rounds = 0, throwsRangeError);
    s
      ..teamCount = 4
      ..turnSeconds = 90
      ..rounds = 5;
    expect(CharadesSettings.fromJson(s.toJson()).toJson(), s.toJson());
    expect(
      CharadesSettings.fromJson({'teams': 9, 'seconds': 'x'}).toJson(),
      CharadesSettings().toJson(),
    );
  });

  testWidgets('a full two-team game from setup to winner', (t) async {
    final app = TestApp(
      cards: [
        for (var i = 0; i < 9; i++) WordCard(word: 'Word $i', similar: 's$i'),
      ],
    );
    await app.open(t, 'Act It Out');
    await tapText(t, 'Test deck');
    for (var i = 0; i < 2; i++) {
      await t.ensureVisible(find.byTooltip('Less').last);
      await t.tap(find.byTooltip('Less').last);
      await t.pumpAndSettle();
    }
    expect(app.settings.saved['rounds'], 1);
    await tapText(t, 'Start');

    expect(find.text('Pass to Asha'), findsOneWidget);
    expect(find.textContaining('Word '), findsNothing);
    await tapText(t, 'Start turn');
    await tapText(t, 'Correct');
    await tapText(t, 'Skip');
    await tapText(t, 'Correct');
    expect(find.text('Score: 2'), findsOneWidget);

    await t.tap(find.byTooltip('Pause'));
    await app.pass(t, 500);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.textContaining('Word '), findsNothing);
    await t.tap(find.byTooltip('Resume'));
    await app.pass(t, 60);
    expect(find.text("Time's up! +2"), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.byIcon(Icons.redo), findsOneWidget);

    await tapText(t, 'Next turn');
    expect(find.text('Pass to Bilal'), findsOneWidget);
    await tapText(t, 'Start turn');
    await app.pass(t, 60);
    expect(find.text('Team 1 wins!'), findsOneWidget);

    await tapText(t, 'Play again');
    expect(find.text('Pass to Asha'), findsOneWidget);
    expect(app.awake.calls, [true]);
  });
}
