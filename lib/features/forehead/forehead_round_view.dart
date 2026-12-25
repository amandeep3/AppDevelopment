/// One running round: the word, the clock, tilts and the backup buttons.
/// Does not own scoring (WordTurn) or tilt detection (TiltDetector).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/models/round_timer.dart';
import '../../core/models/word_turn.dart';
import '../../core/services/buzz.dart';
import '../../core/services/providers.dart';
import '../../core/services/tilt_detector.dart';
import '../../core/widgets/big_word.dart';
import '../../core/widgets/countdown_view.dart';
import '../../core/widgets/motion.dart';

/// How a marked word is shown: by icon and brightness as well as colour.
enum _Flash {
  correct(Paints.green, Icons.check_circle),
  pass(Color(0xFF5A2A6B), Icons.redo);

  const _Flash(this.colour, this.icon);

  final Color colour;
  final IconData icon;
}

class ForeheadRoundView extends ConsumerStatefulWidget {
  const ForeheadRoundView({
    super.key,
    required this.turn,
    required this.timer,
    required this.onTimeUp,
  });

  final WordTurn turn;
  final RoundTimer timer;
  final VoidCallback onTimeUp;

  @override
  ConsumerState<ForeheadRoundView> createState() => _ForeheadRoundViewState();
}

class _ForeheadRoundViewState extends ConsumerState<ForeheadRoundView> {
  final _detector = TiltDetector();
  late final StreamSubscription<double> _readings;
  Timer? _flashTimer;
  _Flash? _flash;

  @override
  void initState() {
    super.initState();
    // Phones without the sensor report an error; the buttons still work.
    _readings = ref
        .read(tiltReadingsProvider)()
        .listen(_onReading, onError: (Object _) {});
  }

  @override
  void dispose() {
    _readings.cancel();
    _flashTimer?.cancel();
    super.dispose();
  }

  void _onReading(double z) {
    // Always fed, so the detector stays right about the phone's position.
    final tilt = _detector.add(z);
    if (tilt != null) _mark(guessed: tilt == Tilt.down);
  }

  void _mark({required bool guessed}) {
    if (!widget.timer.isRunning) return;
    guessed ? Buzz.correct() : Buzz.pass();
    setState(() {
      guessed ? widget.turn.correct() : widget.turn.pass();
      _flash = guessed ? _Flash.correct : _Flash.pass;
    });
    _flashTimer?.cancel();
    _flashTimer = Timer(
      const Duration(milliseconds: 500),
      () => setState(() => _flash = null),
    );
  }

  Widget? _flashIcon() {
    final flash = _flash;
    if (flash == null) return null;
    return PopIn(
      key: ValueKey(widget.turn.results.length),
      child: Icon(flash.icon, size: 56),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      // Colour arrives at once and fades away.
      duration: motionTime(
        context,
        Duration(milliseconds: _flash == null ? 250 : 0),
      ),
      color: _flash?.colour ?? Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
          child: TimerRunner(
            timer: widget.timer,
            onFinished: widget.onTimeUp,
            builder: (context, view) => Column(
              children: [
                Row(
                  children: [
                    SizedBox(width: 64, child: _flashIcon()),
                    Expanded(child: CompactCountdown(view: view)),
                    const SizedBox(width: 64),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: BigWord(
                    word: widget.turn.word,
                    hidden: !view.running,
                    size: 130,
                    flash: _flash?.colour,
                  ),
                ),
                const SizedBox(height: 12),
                _Buttons(enabled: view.running, onMark: _mark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.enabled, required this.onMark});

  final bool enabled;
  final void Function({required bool guessed}) onMark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: enabled ? () => onMark(guessed: false) : null,
            child: const Text('Pass'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FilledButton(
            style: correctButton,
            onPressed: enabled ? () => onMark(guessed: true) : null,
            child: const Text('Correct'),
          ),
        ),
      ],
    );
  }
}
