/// Owns the app's dark theme: colours, text sizes and tap-target sizes.
/// Does not own the layout of any screen.
library;

import 'package:material_ui/material_ui.dart';

const double _minTapHeight = 56;

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFFF7A1A),
    brightness: Brightness.dark,
  );
  const buttonText = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
  const buttonSize = Size(64, _minTapHeight);

  return ThemeData(
    colorScheme: scheme,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 20),
      bodyMedium: TextStyle(fontSize: 18),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(_minTapHeight),
      ),
    ),
  );
}
