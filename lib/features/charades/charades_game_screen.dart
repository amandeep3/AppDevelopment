/// Runs a game of Act It Out: moves between ready, acting and summary.
/// Does not own the rules (CharadesGame, WordTurn).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/deck.dart';
import '../../core/models/round_timer.dart';
import '../../core/models/team.dart';
import '../../core/models/word_turn.dart';
import '../../core/services/buzz.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/celebration.dart';
import '../../core/widgets/keeps_screen_on.dart';
import '../../core/widgets/leave_guard.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/truck_art.dart';
import 'charades_game.dart';
import 'charades_settings.dart';
import 'charades_views.dart';

class CharadesGameScreen extends ConsumerStatefulWidget {
  const CharadesGameScreen({
    super.key,
    required this.teams,
    required this.deck,
    required this.settings,
  });

  final List<Team> teams;
  final Deck deck;
  final CharadesSettings settings;

  @override
  ConsumerState<CharadesGameScreen> createState() => _CharadesGameScreenState();
}

class _CharadesGameScreenState extends ConsumerState<CharadesGameScreen>
    with KeepsScreenOn {
  late CharadesGame _game = _newGame();
  RoundTimer? _timer;

  /// Null while waiting for the next actor to start.
  WordTurn? _turn;

  CharadesGame _newGame() =>
      CharadesGame(teams: widget.teams, rounds: widget.settings.rounds);

  void _startTurn() => setState(() {
    final picker = ref.read(cardPickersProvider).forDeck(widget.deck);
    _turn = WordTurn(() => picker.next().word);
    _timer = RoundTimer(
      Duration(seconds: widget.settings.turnSeconds),
      ref.read(clockProvider),
    );
  });

  void _timeUp() {
    Buzz.timeUp();
    setState(() {
      final turn = _turn!..end();
      _game.finishTurn(turn.score);
    });
  }

  void _next() => setState(() => _turn = null);

  void _playAgain() => setState(() {
    _game = _newGame();
    _turn = null;
  });

  @override
  Widget build(BuildContext context) {
    return LeaveGuard(
      child: Scaffold(
        appBar: const PaintedAppBar('Act It Out'),
        body: SafeArea(
          child: Celebration(
            key: ValueKey(_game),
            show: _game.isOver,
            child: PageWidth(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: EnterScreen(
                  key: ValueKey((_turn, _turn?.ended)),
                  child: _view(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _view() {
    final turn = _turn;
    if (turn == null) {
      return CharadesReadyView(game: _game, onStart: _startTurn);
    }
    if (!turn.ended) {
      return CharadesActView(
        timer: _timer!,
        turn: turn,
        onCorrect: () => setState(turn.correct),
        onSkip: () => setState(turn.pass),
        onTimeUp: _timeUp,
      );
    }
    return CharadesSummaryView(
      game: _game,
      turn: turn,
      onNext: _next,
      onPlayAgain: _playAgain,
      onFinish: () => Navigator.pop(context),
    );
  }
}
