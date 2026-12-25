/// Text painted as large as its board allows, never breaking inside a word.
/// Ignores the phone's text size, since it already fills the space.
/// Needs a bounded width and height. Does not own what it shows.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

class FittedWord extends StatelessWidget {
  const FittedWord(
    this.text, {
    super.key,
    required this.largest,
    required this.colour,
  });

  static const double _smallest = 12;

  final String text;
  final double largest;
  final Color colour;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        style: signStyle(_bestSize(context, box.biggest), color: colour),
      ),
    ),
  );

  double _bestSize(BuildContext context, Size box) {
    final base = DefaultTextStyle.of(context).style;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textAlign: TextAlign.center,
    );
    var size = largest;
    while (size > _smallest &&
        !_fits(painter, base.merge(signStyle(size)), box)) {
      size -= 2;
    }
    painter.dispose();
    return size;
  }

  bool _fits(TextPainter painter, TextStyle style, Size box) {
    // One word to a line, so the width is that of the longest word.
    painter
      ..text = TextSpan(text: text.replaceAll(' ', '\n'), style: style)
      ..layout();
    if (painter.width > box.width) return false;
    painter
      ..text = TextSpan(text: text, style: style)
      ..layout(maxWidth: box.width);
    return painter.height <= box.height;
  }
}
