/// Runs rounds of Odd One Out: shows the view for each phase and keeps the
/// running scores. Does not own the round rules (ImposterRound).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/deck.dart';
import '../../core/models/player.dart';
import '../../core/models/round_timer.dart';
import '../../core/models/score_board.dart';
import '../../core/services/buzz.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/celebration.dart';
import '../../core/widgets/countdown_view.dart';
import '../../core/widgets/keeps_screen_on.dart';
import '../../core/widgets/leave_guard.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/shrink_to_fit.dart';
import '../../core/widgets/truck_art.dart';
import 'imposter_round.dart';
import 'imposter_settings.dart';
import 'reveal_view.dart';
import 'round_end_views.dart';
import 'vote_view.dart';

class ImposterGameScreen extends ConsumerStatefulWidget {
  const ImposterGameScreen({
    super.key,
    required this.players,
    required this.deck,
    required this.settings,
  });

  final List<Player> players;
  final Deck deck;
  final ImposterSettings settings;

  @override
  ConsumerState<ImposterGameScreen> createState() => _ImposterGameScreenState();
}

class _ImposterGameScreenState extends ConsumerState<ImposterGameScreen>
    with KeepsScreenOn {
  late final _board = ScoreBoard({
    for (final p in widget.players) p.id: p.name,
  });
  late ImposterRound _round = _newRound();
  late RoundTimer _timer = _newTimer();

  ImposterRound _newRound() => ImposterRound(
    players: widget.players,
    card: ref.read(cardPickersProvider).forDeck(widget.deck).next(),
    mode: widget.settings.mode,
    random: ref.read(randomProvider),
  );

  RoundTimer _newTimer() => RoundTimer(
    Duration(minutes: widget.settings.discussionMinutes),
    ref.read(clockProvider),
  );

  void _discussAgain() => setState(() {
    _round.discussAgain();
    _timer = _newTimer();
  });

  void _nextRound() => setState(() {
    _round = _newRound();
    _timer = _newTimer();
  });

  /// Runs a step that may end the round, then banks any points.
  void _step(VoidCallback step) => setState(() {
    step();
    _round.points.forEach(_board.add);
  });

  @override
  Widget build(BuildContext context) {
    return LeaveGuard(
      child: Scaffold(
        appBar: const PaintedAppBar('Odd One Out'),
        body: SafeArea(
          child: Celebration(
            key: ValueKey(_round),
            show: _round.phase == ImposterPhase.result,
            child: PageWidth(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: EnterScreen(
                  key: ValueKey((_round, _round.phase, _round.revealPlayer.id)),
                  child: _phase(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _phase() => switch (_round.phase) {
    ImposterPhase.reveal => RevealView(
      key: ValueKey((_round, _round.revealPlayer.id)),
      player: _round.revealPlayer,
      word: _round.wordFor(_round.revealPlayer),
      isLast: _round.isLastReveal,
      onDone: () => setState(_round.nextReveal),
    ),
    ImposterPhase.discuss => _DiscussView(
      timer: _timer,
      onVote: () => setState(_round.startVote),
    ),
    ImposterPhase.vote => VoteView(
      players: _round.players,
      onPicked: (player) => _step(() => _round.pick(player)),
      onTie: _discussAgain,
    ),
    ImposterPhase.guess => GuessView(
      name: _round.imposter.name,
      onJudged: (right) => _step(() => _round.judgeGuess(right: right)),
    ),
    ImposterPhase.result => ResultView(
      round: _round,
      board: _board,
      onNextRound: _nextRound,
      onFinish: () => Navigator.pop(context),
    ),
  };
}

class _DiscussView extends StatelessWidget {
  const _DiscussView({required this.timer, required this.onVote});

  final RoundTimer timer;
  final VoidCallback onVote;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Discuss!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Text(
          'Take turns giving a clue about your word. Do not say the word.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ShrinkToFit(
            child: CountdownView(timer: timer, onFinished: Buzz.timeUp),
          ),
        ),
        FilledButton(onPressed: onVote, child: const Text('Pick a player')),
      ],
    );
  }
}
