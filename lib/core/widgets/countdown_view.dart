/// Runs a RoundTimer on screen. Owns ticking, and pausing when the app goes to
/// the background. Does not own what happens when time is up.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/round_timer.dart';

/// What a [TimerRunner] builder needs to draw one moment of a countdown.
class TimerView {
  const TimerView({
    required this.seconds,
    required this.running,
    required this.toggle,
  });

  final int seconds;
  final bool running;
  final VoidCallback toggle;
}

/// Starts [timer] on appearing and rebuilds as the seconds change.
class TimerRunner extends StatefulWidget {
  const TimerRunner({
    super.key,
    required this.timer,
    required this.builder,
    this.onFinished,
  });

  final RoundTimer timer;
  final VoidCallback? onFinished;
  final Widget Function(BuildContext context, TimerView view) builder;

  @override
  State<TimerRunner> createState() => _TimerRunnerState();
}

class _TimerRunnerState extends State<TimerRunner> {
  late final AppLifecycleListener _lifecycle;
  Timer? _ticker;
  int? _shownSeconds;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _pause);
    _resume();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _lifecycle.dispose();
    widget.timer.pause();
    super.dispose();
  }

  void _resume() {
    if (widget.timer.isFinished) return;
    widget.timer.start();
    _shownSeconds = widget.timer.secondsLeft;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _pause() {
    if (!widget.timer.isRunning) return;
    _ticker?.cancel();
    setState(widget.timer.pause);
  }

  void _tick() {
    final seconds = widget.timer.secondsLeft;
    if (seconds == _shownSeconds) return;
    setState(() => _shownSeconds = seconds);
    if (widget.timer.isFinished) {
      _ticker?.cancel();
      widget.onFinished?.call();
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    TimerView(
      seconds: widget.timer.secondsLeft,
      running: widget.timer.isRunning,
      toggle: () => widget.timer.isRunning ? _pause() : setState(_resume),
    ),
  );
}

/// The time left as m:ss, turning red for the last ten seconds.
class TimeText extends StatelessWidget {
  const TimeText(this.seconds, {super.key, this.fontSize = 80});

  final int seconds;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      formatSeconds(seconds),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: seconds <= 10 ? scheme.error : scheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// A large countdown with a pause button.
class CountdownView extends StatelessWidget {
  const CountdownView({super.key, required this.timer, this.onFinished});

  final RoundTimer timer;
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    return TimerRunner(
      timer: timer,
      onFinished: onFinished,
      builder: (context, view) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TimeText(view.seconds),
          if (view.seconds == 0)
            const Text("Time's up!")
          else
            TextButton.icon(
              onPressed: view.toggle,
              icon: Icon(view.running ? Icons.pause : Icons.play_arrow),
              label: Text(view.running ? 'Pause' : 'Resume'),
            ),
        ],
      ),
    );
  }
}

/// A small countdown for screens where the word matters most.
class CompactCountdown extends StatelessWidget {
  const CompactCountdown({super.key, required this.view});

  final TimerView view;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TimeText(view.seconds, fontSize: 40),
          const SizedBox(width: 8),
          IconButton(
            onPressed: view.toggle,
            tooltip: view.running ? 'Pause' : 'Resume',
            iconSize: 36,
            icon: Icon(view.running ? Icons.pause : Icons.play_arrow),
          ),
        ],
      ),
    );
  }
}

String formatSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
