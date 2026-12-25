/// Runs Forehead Guess: choose, get ready, round, result. Owns switching the
/// phone to landscape for a round. Does not own the rules (ForeheadGame).
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/deck.dart';
import '../../core/models/player.dart';
import '../../core/models/round_timer.dart';
import '../../core/models/word_turn.dart';
import '../../core/services/buzz.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/celebration.dart';
import '../../core/widgets/keeps_screen_on.dart';
import '../../core/widgets/leave_guard.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/truck_art.dart';
import 'forehead_game.dart';
import 'forehead_round_view.dart';
import 'forehead_settings.dart';
import 'forehead_views.dart';

enum _Stage { choose, getReady, playing, result }

class ForeheadGameScreen extends ConsumerStatefulWidget {
  const ForeheadGameScreen({
    super.key,
    required this.players,
    required this.deck,
    required this.settings,
  });

  static const int getReadySeconds = 3;

  final List<Player> players;
  final Deck deck;
  final ForeheadSettings settings;

  @override
  ConsumerState<ForeheadGameScreen> createState() => _ForeheadGameScreenState();
}

class _ForeheadGameScreenState extends ConsumerState<ForeheadGameScreen>
    with KeepsScreenOn {
  late final _game = ForeheadGame(widget.players);
  _Stage _stage = _Stage.choose;
  late RoundTimer _timer;
  late WordTurn _turn;
  late String _guesser;

  @override
  void dispose() {
    _setLandscape(false);
    super.dispose();
  }

  void _setLandscape(bool on) => SystemChrome.setPreferredOrientations(
    on
        ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
        : [DeviceOrientation.portraitUp],
  ).ignore();

  RoundTimer _timerFor(int seconds) =>
      RoundTimer(Duration(seconds: seconds), ref.read(clockProvider));

  void _getReady() {
    _setLandscape(true);
    setState(() {
      _timer = _timerFor(ForeheadGameScreen.getReadySeconds);
      _stage = _Stage.getReady;
    });
  }

  void _play() => setState(() {
    final picker = ref.read(cardPickersProvider).forDeck(widget.deck);
    _turn = WordTurn(() => picker.next().word);
    _guesser = _game.player.name;
    _timer = _timerFor(widget.settings.roundSeconds);
    _stage = _Stage.playing;
  });

  void _timeUp() {
    _setLandscape(false);
    Buzz.timeUp();
    setState(() {
      _turn.end();
      _game.finishRound(_turn.score);
      _stage = _Stage.result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fullScreen = _stage == _Stage.getReady || _stage == _Stage.playing;
    return LeaveGuard(
      child: Scaffold(
        appBar: fullScreen ? null : const PaintedAppBar('Forehead Guess'),
        body: fullScreen
            ? _view()
            : SafeArea(
                child: Celebration(
                  show: _stage == _Stage.result && _turn.score > 0,
                  child: PageWidth(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: EnterScreen(key: ValueKey(_stage), child: _view()),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _view() => switch (_stage) {
    _Stage.choose => ForeheadChooseView(
      game: _game,
      onChosen: (player) => setState(() => _game.choose(player)),
      onStart: _getReady,
    ),
    _Stage.getReady => ForeheadGetReadyView(timer: _timer, onReady: _play),
    _Stage.playing => ForeheadRoundView(
      turn: _turn,
      timer: _timer,
      onTimeUp: _timeUp,
    ),
    _Stage.result => ForeheadResultView(
      name: _guesser,
      turn: _turn,
      game: _game,
      onNext: () => setState(() => _stage = _Stage.choose),
      onFinish: () => Navigator.pop(context),
    ),
  };
}
