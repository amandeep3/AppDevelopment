/// The three faces of an Act It Out turn: get ready, act, and turn summary.
/// Does not own the rules or decide what comes next.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/models/round_timer.dart';
import '../../core/models/word_turn.dart';
import '../../core/widgets/big_word.dart';
import '../../core/widgets/countdown_view.dart';
import '../../core/widgets/score_board_view.dart';
import '../../core/widgets/truck_art.dart';
import '../../core/widgets/word_results_view.dart';
import 'charades_game.dart';

class CharadesReadyView extends StatelessWidget {
  const CharadesReadyView({
    super.key,
    required this.game,
    required this.onStart,
  });

  final CharadesGame game;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final actor = game.actor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text('Round ${game.round} of ${game.rounds}'),
                  const SizedBox(height: 16),
                  if (game.teams.length > 1)
                    Text(game.team.name, style: theme.titleLarge),
                  Text(
                    actor == null ? 'Choose an actor' : 'Pass to ${actor.name}',
                    textAlign: TextAlign.center,
                    style: theme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Act out the word. No talking, no pointing at things.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        FilledButton(onPressed: onStart, child: const Text('Start turn')),
      ],
    );
  }
}

class CharadesActView extends StatelessWidget {
  const CharadesActView({
    super.key,
    required this.timer,
    required this.turn,
    required this.onCorrect,
    required this.onSkip,
    required this.onTimeUp,
  });

  final RoundTimer timer;
  final WordTurn turn;
  final VoidCallback onCorrect;
  final VoidCallback onSkip;
  final VoidCallback onTimeUp;

  @override
  Widget build(BuildContext context) {
    return TimerRunner(
      timer: timer,
      onFinished: onTimeUp,
      builder: (context, view) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CompactCountdown(view: view, fontSize: 60),
          const SizedBox(height: 16),
          Expanded(
            child: BigWord(word: turn.word, hidden: !view.running),
          ),
          const SizedBox(height: 8),
          Text(
            'Score: ${turn.score}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 88,
            child: FilledButton(
              style: correctButton,
              onPressed: view.running ? onCorrect : null,
              child: const Text('Correct'),
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: view.running ? onSkip : null,
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }
}

class CharadesSummaryView extends StatelessWidget {
  const CharadesSummaryView({
    super.key,
    required this.game,
    required this.turn,
    required this.onNext,
    required this.onPlayAgain,
    required this.onFinish,
  });

  final CharadesGame game;
  final WordTurn turn;
  final VoidCallback onNext;
  final VoidCallback onPlayAgain;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              if (game.isOver) ...[_wheel(), const SizedBox(height: 16)],
              Text(
                _headline(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ScoreBoardView(board: game.board),
              const SizedBox(height: 16),
              WordResultsView(results: turn.results),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (game.isOver) ...[
          FilledButton(onPressed: onPlayAgain, child: const Text('Play again')),
          TextButton(onPressed: onFinish, child: const Text('Finish game')),
        ] else
          FilledButton(onPressed: onNext, child: const Text('Next turn')),
      ],
    );
  }

  Widget _wheel() {
    final leaders = game.leaders;
    if (game.teams.length == 1) {
      return ResultWheel(
        caption: 'Score',
        text: '${game.board.rows.single.score}',
      );
    }
    return leaders.length == 1
        ? ResultWheel(caption: 'Winner', text: leaders.single)
        : const ResultWheel(caption: 'Shared win', text: 'Tie');
  }

  String _headline() {
    if (!game.isOver) return "Time's up! +${turn.score}";
    if (game.teams.length == 1) {
      return 'Final score: ${game.board.rows.single.score}';
    }
    final leaders = game.leaders;
    return leaders.length == 1
        ? '${leaders.single} wins!'
        : "It's a tie: ${leaders.join(' and ')}!";
  }
}
