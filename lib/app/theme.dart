/// Owns the app's look, "Truck art": colours, fonts, borders and tap-target
/// sizes. Does not own the layout of any screen.
library;

import 'package:material_ui/material_ui.dart';

/// The paint tin. White, yellow and the soft red read on blue and navy;
/// brown and red read on yellow.
abstract final class Paints {
  static const blue = Color(0xFF123E94);
  static const navy = Color(0xFF0B2A68);
  static const yellow = Color(0xFFFFD21F);
  static const yellowEdge = Color(0xFFB98900);
  static const brown = Color(0xFF3A1200);
  static const red = Color(0xFFC81D30);
  static const redEdge = Color(0xFF7D0F1C);
  static const wordRed = Color(0xFFA81224);
  static const green = Color(0xFF08703F);
  static const greenEdge = Color(0xFF04391F);
  static const softRed = Color(0xFFFFA6AD);
}

/// The sign-painter's lettering. It has one weight, so never ask for bold.
/// Scripts it lacks, such as Hindi, fall back to the body font.
const _bodyFont = 'Mukta';

TextStyle signStyle(double size, {Color? color}) => TextStyle(
  fontFamily: 'Shrikhand',
  fontFamilyFallback: const [_bodyFont],
  fontWeight: FontWeight.w400,
  fontSize: size,
  height: 1.15,
  color: color,
);

const double _minTapHeight = 56;
const _corners = BorderRadius.all(Radius.circular(14));
const _whiteLine = BorderSide(color: Colors.white, width: 3);

/// A white-lined panel with a solid lower edge, like painted board.
class PaintedBorder extends RoundedRectangleBorder {
  const PaintedBorder({
    super.side = _whiteLine,
    super.borderRadius = _corners,
    required this.edge,
  });

  static const double depth = 6;

  final Color edge;

  @override
  PaintedBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => PaintedBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    edge: edge,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final board = getOuterPath(rect, textDirection: textDirection);
    final under = Path.combine(
      PathOperation.difference,
      board.shift(const Offset(0, depth)),
      board,
    );
    canvas.drawPath(under, Paint()..color = edge);
    super.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) =>
      other is PaintedBorder && super == other && other.edge == edge;

  @override
  int get hashCode => Object.hash(super.hashCode, edge);
}

ButtonStyle _panelButton(Color colour, Color edge) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(64, _minTapHeight)),
  textStyle: WidgetStatePropertyAll(signStyle(22)),
  backgroundColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled) ? Paints.navy : colour,
  ),
  foregroundColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled) ? Colors.white70 : Colors.white,
  ),
  shape: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled)
        ? const RoundedRectangleBorder(
            borderRadius: _corners,
            side: BorderSide(color: Colors.white38, width: 3),
          )
        : PaintedBorder(edge: edge),
  ),
);

/// For the button that marks a word as guessed.
final ButtonStyle correctButton = _panelButton(Paints.green, Paints.greenEdge);

const _scheme = ColorScheme.dark(
  primary: Paints.yellow,
  onPrimary: Paints.brown,
  primaryContainer: Paints.yellow,
  onPrimaryContainer: Paints.brown,
  secondary: Paints.yellow,
  onSecondary: Paints.brown,
  secondaryContainer: Paints.yellow,
  onSecondaryContainer: Paints.brown,
  tertiary: Color(0xFF52CF95),
  onTertiary: Paints.greenEdge,
  error: Paints.softRed,
  onError: Paints.redEdge,
  surface: Paints.blue,
  onSurface: Colors.white,
  onSurfaceVariant: Colors.white,
  surfaceContainerLowest: Paints.navy,
  surfaceContainerLow: Paints.navy,
  surfaceContainer: Paints.navy,
  surfaceContainerHigh: Paints.navy,
  surfaceContainerHighest: Paints.navy,
  outline: Colors.white70,
  outlineVariant: Colors.white38,
);

ThemeData buildAppTheme() {
  const bodyBold = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );
  return ThemeData(
    colorScheme: _scheme,
    fontFamily: _bodyFont,
    textTheme: TextTheme(
      headlineMedium: signStyle(34, color: Paints.yellow),
      titleLarge: signStyle(25, color: Paints.yellow),
      bodyLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      bodyMedium: const TextStyle(fontSize: 18, height: 1.35),
    ),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      titleTextStyle: signStyle(26, color: Colors.white),
    ),
    dialogTheme: DialogThemeData(
      titleTextStyle: signStyle(26, color: Paints.yellow),
      shape: const RoundedRectangleBorder(
        borderRadius: _corners,
        side: _whiteLine,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: _panelButton(Paints.red, Paints.redEdge),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, _minTapHeight)),
        textStyle: const WidgetStatePropertyAll(bodyBold),
        backgroundColor: const WidgetStatePropertyAll(Paints.navy),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.disabled) ? Colors.white70 : Colors.white,
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: _corners),
        ),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? const BorderSide(color: Colors.white38, width: 3)
              : _whiteLine,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, _minTapHeight),
        textStyle: bodyBold,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(_minTapHeight),
      ),
    ),
  );
}

/// The colours to use on white paper, such as the scoreboard.
ThemeData paperTheme(ThemeData theme) => theme.copyWith(
  colorScheme: const ColorScheme.light(
    primary: Paints.green,
    onSurface: Paints.navy,
    onSurfaceVariant: Paints.navy,
  ),
  textTheme: theme.textTheme.apply(
    bodyColor: Paints.navy,
    displayColor: Paints.navy,
  ),
);
