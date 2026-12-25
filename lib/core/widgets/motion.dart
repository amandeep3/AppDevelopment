/// Short entrance animations shared by all games. Owns timing and curves, and
/// turns itself off when the phone asks for reduced motion.
/// Only ever animates things in: a screen fading out could still catch a
/// double tap and skip a player.
library;

import 'package:material_ui/material_ui.dart';

const Duration _enterTime = Duration(milliseconds: 280);
const Duration _popTime = Duration(milliseconds: 260);
const Duration _countTime = Duration(milliseconds: 700);

/// Returns [time], or zero if the phone is set to reduce motion.
Duration motionTime(BuildContext context, Duration time) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : time;

/// Slides and fades a new screen into place. Needs a key that changes with
/// the content, or it only plays once.
class EnterScreen extends StatelessWidget {
  const EnterScreen({required super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionTime(context, _enterTime),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(48 * (1 - t), 0),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Springs something small into place, such as a new word or number.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.from = 0.7});

  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: 1),
      duration: motionTime(context, _popTime),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}

/// A score that counts up from zero.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: motionTime(context, _countTime),
      curve: Curves.easeOut,
      builder: (context, shown, _) => Text('$shown', style: style),
    );
  }
}
