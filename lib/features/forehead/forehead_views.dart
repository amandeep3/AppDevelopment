/// The still screens around a round: choose a player, get ready, and results.
/// Does not own the rules or decide what comes next.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/models/player.dart';
import '../../core/models/round_timer.dart';
import '../../core/models/word_turn.dart';
import '../../core/widgets/countdown_view.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/score_board_view.dart';
import '../../core/widgets/shrink_to_fit.dart';
import '../../core/widgets/truck_art.dart';
import '../../core/widgets/word_results_view.dart';
import 'forehead_game.dart';

class ForeheadChooseView extends StatelessWidget {
  const ForeheadChooseView({
    super.key,
    required this.game,
    required this.onChosen,
    required this.onStart,
  });

  final ForeheadGame game;
  final ValueChanged<Player> onChosen;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Text('Who is guessing?', style: theme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final player in game.players)
                    ChoiceChip(
                      label: Text(
                        player.name,
                        style: const TextStyle(fontSize: 18),
                      ),
                      padding: const EdgeInsets.all(10),
                      selected: player == game.player,
                      onSelected: (_) => onChosen(player),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              const _HowToRow(
                icon: Icons.stay_current_landscape,
                text: 'Hold the phone sideways on your forehead, screen out.',
              ),
              const _HowToRow(
                icon: Icons.arrow_downward,
                text: 'Got it? Tilt the screen down to the floor.',
              ),
              const _HowToRow(
                icon: Icons.arrow_upward,
                text: 'Pass? Tilt the screen up to the ceiling.',
              ),
              const _HowToRow(
                icon: Icons.screen_rotation,
                text: 'Bring it upright again for the next word.',
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: onStart,
          child: Text('Start for ${game.player.name}'),
        ),
      ],
    );
  }
}

class _HowToRow extends StatelessWidget {
  const _HowToRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class ForeheadGetReadyView extends StatelessWidget {
  const ForeheadGetReadyView({
    super.key,
    required this.timer,
    required this.onReady,
  });

  final RoundTimer timer;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ShrinkToFit(
        child: TimerRunner(
          timer: timer,
          onFinished: onReady,
          builder: (context, view) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Phone on your forehead!'),
              PopIn(
                key: ValueKey(view.seconds),
                from: 1.5,
                child: Text(
                  '${view.seconds}',
                  style: signStyle(130, color: Paints.yellow),
                ),
              ),
              // Only seen after the app was sent to the background.
              if (!view.running && view.seconds > 0)
                FilledButton(
                  onPressed: view.toggle,
                  child: const Text('Resume'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ForeheadResultView extends StatelessWidget {
  const ForeheadResultView({
    super.key,
    required this.name,
    required this.turn,
    required this.game,
    required this.onNext,
    required this.onFinish,
  });

  final String name;
  final WordTurn turn;
  final ForeheadGame game;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              ResultWheel(caption: name, text: '${turn.score}'),
              const SizedBox(height: 16),
              Text(
                '$name got ${turn.score}!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              WordResultsView(results: turn.results),
              const SizedBox(height: 16),
              ScoreBoardView(board: game.board),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: onNext, child: const Text('Next round')),
        TextButton(onPressed: onFinish, child: const Text('Finish game')),
      ],
    );
  }
}
