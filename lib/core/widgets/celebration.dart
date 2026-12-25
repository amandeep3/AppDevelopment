/// One burst of confetti over a result. Never blocks taps, and does nothing
/// when the phone is set to reduce motion. Does not decide who has won.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

class Celebration extends StatelessWidget {
  const Celebration({super.key, required this.show, required this.child});

  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (show && !MediaQuery.disableAnimationsOf(context))
          const IgnorePointer(child: _Confetti()),
      ],
    );
  }
}

class _Confetti extends StatefulWidget {
  const _Confetti();

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti>
    with SingleTickerProviderStateMixin {
  static const int _pieces = 70;
  static final Random _random = Random();

  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();
  final List<_Piece> _burst = [
    for (var i = 0; i < _pieces; i++) _Piece(_random, i),
  ];

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ConfettiPainter(_time, _burst, [
        scheme.primary,
        scheme.tertiary,
        scheme.onSurface,
        scheme.error,
      ]),
    );
  }
}

class _Piece {
  _Piece(Random random, this.index)
    : across = random.nextDouble() * 2 - 1,
      lift = 0.5 + random.nextDouble() * 0.6,
      spin = random.nextDouble() * 12 - 6,
      size = 6 + random.nextDouble() * 6;

  final int index;
  final double across;
  final double lift;
  final double spin;
  final double size;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.time, this.burst, this.colours) : super(repaint: time);

  final Animation<double> time;
  final List<_Piece> burst;
  final List<Color> colours;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (t >= 1) return;
    final paint = Paint();
    for (final piece in burst) {
      // Thrown up from the lower middle, then pulled down by gravity.
      final x =
          size.width * (0.5 + piece.across * 0.6 * Curves.easeOut.transform(t));
      final y = size.height * (0.6 - piece.lift * 1.9 * t + 2.3 * t * t);
      paint.color = colours[piece.index % colours.length].withValues(
        alpha: t < 0.7 ? 1 : (1 - t) / 0.3,
      );
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 1.6,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.burst != burst;
}
