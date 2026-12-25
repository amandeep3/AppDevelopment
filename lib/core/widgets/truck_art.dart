/// The painted decoration: petal borders, flowers, word panels, paper cards
/// and the wheel. Does not own colours (theme) or any game content.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'motion.dart';

/// A row of painted petals across the screen.
class PetalStrip extends StatelessWidget implements PreferredSizeWidget {
  const PetalStrip({super.key, this.flipped = false});

  static const double height = 20;

  /// Petals hang down by default and stand up when flipped.
  final bool flipped;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) => Transform.flip(
    flipY: flipped,
    child: const CustomPaint(
      size: Size(double.infinity, height),
      painter: _PetalPainter(),
    ),
  );
}

class _PetalPainter extends CustomPainter {
  const _PetalPainter();

  static const _colours = [
    Paints.yellow,
    Paints.red,
    Colors.white,
    Paints.green,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Stretched slightly so that the row ends on a whole petal.
    final count = max(1, (size.width / 30).round());
    final width = size.width / count;
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < count; i++) {
      final centre = Offset(width * (i + 0.5), 0);
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: centre,
            width: width,
            height: size.height * 2,
          ),
          Paint()..color = _colours[i % _colours.length],
        )
        ..drawCircle(
          centre.translate(0, size.height * 0.4),
          4,
          Paint()..color = Paints.blue,
        );
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) => false;
}

/// The app bar used on every screen but Home.
class PaintedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PaintedAppBar(this.title, {super.key});

  final String title;

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + PetalStrip.height);

  @override
  Widget build(BuildContext context) =>
      AppBar(title: Text(title), bottom: const PetalStrip());
}

/// Keeps a page from stretching across a tablet.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  static const double widest = 600;

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: widest),
      child: SizedBox.expand(child: child),
    ),
  );
}

class Flower extends StatelessWidget {
  const Flower({super.key, required this.colour, this.size = 44});

  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FlowerPainter(colour));
}

class _FlowerPainter extends CustomPainter {
  const _FlowerPainter(this.colour);

  static const _petals = 8;

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 100;
    canvas.translate(size.width / 2, size.height / 2);
    final petal = Rect.fromCenter(
      center: Offset(0, -30 * unit),
      width: 26 * unit,
      height: 38 * unit,
    );
    for (var i = 0; i < _petals; i++) {
      canvas
        ..drawOval(petal, Paint()..color = colour)
        ..rotate(2 * pi / _petals);
    }
    final middle = colour == Paints.red ? Paints.yellow : Paints.blue;
    canvas.drawCircle(Offset.zero, 15 * unit, Paint()..color = middle);
  }

  @override
  bool shouldRepaint(_FlowerPainter old) => old.colour != colour;
}

/// The big board a word is painted on. Leaves the flowers out when the board
/// is too small to keep them clear of the word.
class WordPanel extends StatelessWidget {
  const WordPanel({
    super.key,
    this.colour = Paints.yellow,
    this.flowers = true,
    required this.child,
  });

  static const double _flower = 44;

  final Color colour;
  final bool flowers;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: colour,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white, width: 5),
    ),
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: LayoutBuilder(builder: _content),
    ),
  );

  Widget _content(BuildContext context, BoxConstraints box) {
    final wide = box.maxWidth > box.maxHeight;
    final fits = flowers && box.biggest.shortestSide >= 3 * _flower;
    final padding = switch ((fits, wide)) {
      (false, _) => const EdgeInsets.all(10),
      (true, true) => const EdgeInsets.symmetric(
        horizontal: _flower + 16,
        vertical: 8,
      ),
      (true, false) => const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: _flower + 12,
      ),
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        if (fits) ..._corners(),
        Padding(padding: padding, child: child),
      ],
    );
  }

  List<Widget> _corners() => const [
    Positioned(left: 6, top: 6, child: Flower(colour: Paints.red)),
    Positioned(right: 6, top: 6, child: Flower(colour: Paints.red)),
    Positioned(left: 6, bottom: 6, child: Flower(colour: Paints.green)),
    Positioned(right: 6, bottom: 6, child: Flower(colour: Paints.green)),
  ];
}

/// White paper for lists. Everything inside is drawn in dark colours.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    this.colour = Colors.white,
    this.margin = const EdgeInsets.symmetric(vertical: 5),
    required this.child,
  });

  final Color colour;
  final EdgeInsets margin;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: paperTheme(Theme.of(context)),
    child: Card(
      color: colour,
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

/// A painted wheel that spins in to announce a result. Only repeats what the
/// headline below it says, so screen readers skip it.
class ResultWheel extends StatelessWidget {
  const ResultWheel({super.key, required this.caption, required this.text});

  static const double _size = 220;

  final String caption;
  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: motionTime(context, const Duration(milliseconds: 1100)),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Transform.rotate(
                angle: (t - 1) * 1.5 * pi,
                child: Transform.scale(scale: 0.4 + 0.6 * t, child: child),
              ),
              child: const CustomPaint(
                size: Size.square(_size),
                painter: _WheelPainter(),
              ),
            ),
            SizedBox.square(dimension: _size * 0.52, child: _label()),
          ],
        ),
      ),
    ),
  );

  Widget _label() => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      children: [
        Text(caption),
        Text(text, style: signStyle(44, color: Paints.yellow)),
      ],
    ),
  );
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter();

  static const _rays = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final rim = Rect.fromLTWH(0, 0, size.width, size.height).deflate(4);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 6;
    for (var i = 0; i < _rays; i++) {
      canvas.drawArc(
        rim,
        2 * pi * i / _rays,
        2 * pi / _rays,
        true,
        Paint()..color = i.isEven ? Paints.yellow : Paints.red,
      );
    }
    canvas
      ..drawOval(rim, line)
      ..drawCircle(rim.center, size.width * 0.34, Paint()..color = Paints.navy)
      ..drawCircle(rim.center, size.width * 0.34, line);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => false;
}
