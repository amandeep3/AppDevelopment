/// The caught imposter's guess, and the result with running scores.
/// Does not own the rules or the totals.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/models/score_board.dart';
import '../../core/widgets/score_board_view.dart';
import '../../core/widgets/truck_art.dart';
import 'imposter_round.dart';

class GuessView extends StatelessWidget {
  const GuessView({super.key, required this.name, required this.onJudged});

  final String name;
  final ValueChanged<bool> onJudged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$name is the imposter!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              "$name, say one guess at everyone else's word. "
              'Group, was it right?',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton(
              style: correctButton,
              onPressed: () => onJudged(true),
              child: const Text('Right'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => onJudged(false),
              child: const Text('Wrong'),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.round,
    required this.board,
    required this.onNextRound,
    required this.onFinish,
  });

  final ImposterRound round;
  final ScoreBoard board;
  final VoidCallback onNextRound;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final name = round.imposter.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              ResultWheel(
                caption: round.outcome == ImposterOutcome.escaped
                    ? 'Got away!'
                    : 'Caught!',
                text: name,
              ),
              const SizedBox(height: 16),
              Text(
                _headline(name),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                "Everyone's word: ${round.majorityWord}",
                textAlign: TextAlign.center,
              ),
              Text(
                "$name's word: ${round.imposterWord ?? 'none'}",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ScoreBoardView(board: board),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: onNextRound, child: const Text('Next round')),
        TextButton(onPressed: onFinish, child: const Text('Finish game')),
      ],
    );
  }

  String _headline(String name) => switch (round.outcome!) {
    ImposterOutcome.escaped => '$name was the imposter and got away! +2',
    ImposterOutcome.guessedRight => '$name was caught but guessed right! +2',
    ImposterOutcome.guessedWrong =>
      '$name was caught and guessed wrong! +1 for everyone else',
  };
}
