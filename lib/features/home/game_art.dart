/// The small picture painted on each game's panel. Drawn on a 64 by 64 grid.
/// Does not own the panels.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

enum GameArt { oddOneOut, actItOut, forehead }

class GameArtView extends StatelessWidget {
  const GameArtView(this.art, {super.key, this.size = 72});

  final GameArt art;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GameArtPainter(art));
}

class _GameArtPainter extends CustomPainter {
  const _GameArtPainter(this.art);

  final GameArt art;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    switch (art) {
      case GameArt.oddOneOut:
        _shapes(canvas);
      case GameArt.actItOut:
        _actor(canvas);
      case GameArt.forehead:
        _guesser(canvas);
    }
  }

  /// Three alike and one that is not.
  void _shapes(Canvas canvas) {
    final yellow = Paint()..color = Paints.yellow;
    canvas
      ..drawCircle(const Offset(18, 18), 11, yellow)
      ..drawCircle(const Offset(46, 18), 11, yellow)
      ..drawCircle(const Offset(46, 46), 11, yellow)
      ..drawPath(
        Path()..addPolygon(const [
          Offset(18, 32),
          Offset(32, 46),
          Offset(18, 60),
          Offset(4, 46),
        ], true),
        Paint()..color = Colors.white,
      );
  }

  /// Someone with both arms in the air.
  void _actor(Canvas canvas) {
    final limbs = Paint()
      ..color = Paints.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        Path()
          ..moveTo(8, 12)
          ..lineTo(24, 32)
          ..lineTo(24, 58)
          ..moveTo(56, 12)
          ..lineTo(40, 32)
          ..lineTo(40, 58),
        limbs,
      )
      ..drawRect(
        const Rect.fromLTWH(24, 28, 16, 18),
        Paint()..color = Paints.red,
      )
      ..drawCircle(const Offset(32, 15), 9, Paint()..color = Paints.blue);
  }

  /// A head with the phone held across the forehead.
  void _guesser(Canvas canvas) {
    final yellow = Paint()..color = Paints.yellow;
    canvas
      ..drawArc(
        const Rect.fromLTWH(12, 45, 40, 30),
        3.1416,
        3.1416,
        true,
        yellow,
      )
      ..drawCircle(const Offset(32, 32), 17, yellow)
      ..drawRRect(
        RRect.fromLTRBR(8, 10, 56, 29, const Radius.circular(4)),
        Paint()..color = Colors.white,
      )
      ..drawLine(
        const Offset(18, 19.5),
        const Offset(46, 19.5),
        Paint()
          ..color = Paints.green
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_GameArtPainter old) => old.art != art;
}
