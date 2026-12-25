/// Runs a RoundTimer on screen. Owns ticking, and pausing when the app goes to
/// the background or a dialog covers the game. Does not own what happens when
/// time is up.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../models/round_timer.dart';
import 'motion.dart';

/// What a [TimerRunner] builder needs to draw one moment of a countdown.
class TimerView {
  const TimerView({
    required this.seconds,
    required this.fraction,
    required this.running,
    required this.toggle,
  });

  final int seconds;

  /// Time left, from 1 at the start to 0 at the end.
  final double fraction;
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

  /// Set when a dialog stopped the clock, so closing it starts it again.
  bool _resumeWhenUncovered = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _pause);
    _resume();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs again when a dialog opens or closes. A build always follows, so
    // there is no need for setState.
    final covered = !(ModalRoute.isCurrentOf(context) ?? true);
    if (covered && widget.timer.isRunning) {
      _ticker?.cancel();
      widget.timer.pause();
      _resumeWhenUncovered = true;
    } else if (!covered && _resumeWhenUncovered) {
      _resumeWhenUncovered = false;
      _resume();
    }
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
    _resumeWhenUncovered = false;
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
      fraction: widget.timer.secondsLeft / widget.timer.duration.inSeconds,
      running: widget.timer.isRunning,
      toggle: () => widget.timer.isRunning ? _pause() : setState(_resume),
    ),
  );
}

/// The time left as m:ss, turning red for the last ten seconds and pulsing
/// for the last five.
class TimeText extends StatelessWidget {
  const TimeText(this.seconds, {super.key, this.fontSize = 80});

  final int seconds;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Text(
      formatSeconds(seconds),
      style: signStyle(
        fontSize,
        color: seconds <= 10 ? scheme.error : scheme.primary,
      ),
    );
    if (seconds == 0 || seconds > 5) return text;
    return PopIn(key: ValueKey(seconds), from: 1.3, child: text);
  }
}

/// The time inside a ring that empties as it runs out.
class _TimeRing extends StatelessWidget {
  const _TimeRing({required this.view});

  final TimerView view;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: view.fraction),
            duration: motionTime(context, const Duration(seconds: 1)),
            builder: (context, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 14,
              strokeCap: StrokeCap.round,
              color: view.seconds <= 10 ? scheme.error : scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(40),
            child: FittedBox(child: TimeText(view.seconds)),
          ),
        ],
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
          _TimeRing(view: view),
          const SizedBox(height: 12),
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

/// A painted bar that empties from right to left.
class _TimeBar extends StatelessWidget {
  const _TimeBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 16,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Paints.navy,
      borderRadius: BorderRadius.circular(8),
    ),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: fraction),
      duration: motionTime(context, const Duration(seconds: 1)),
      builder: (context, value, child) => FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value,
        child: child,
      ),
      child: const ColoredBox(color: Paints.red),
    ),
  );
}

/// A small countdown for screens where the word matters most.
class CompactCountdown extends StatelessWidget {
  const CompactCountdown({super.key, required this.view, this.fontSize = 40});

  final TimerView view;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TimeText(view.seconds, fontSize: fontSize),
              const SizedBox(width: 8),
              IconButton(
                onPressed: view.toggle,
                tooltip: view.running ? 'Pause' : 'Resume',
                iconSize: 36,
                icon: Icon(view.running ? Icons.pause : Icons.play_arrow),
              ),
            ],
          ),
        ),
        _TimeBar(fraction: view.fraction),
      ],
    );
  }
}

String formatSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
