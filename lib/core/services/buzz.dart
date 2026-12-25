/// Vibration patterns that can be told apart by feel alone.
/// Does not decide when they happen.
library;

import 'package:flutter/services.dart';

abstract final class Buzz {
  /// One strong tap.
  static void correct() => HapticFeedback.heavyImpact().ignore();

  /// Two light taps.
  static void pass() =>
      _repeat(2, const Duration(milliseconds: 110), HapticFeedback.lightImpact);

  /// Three long buzzes, to be noticed by people not looking at the phone.
  static void timeUp() =>
      _repeat(3, const Duration(milliseconds: 350), HapticFeedback.vibrate);

  static Future<void> _repeat(
    int times,
    Duration gap,
    Future<void> Function() buzz,
  ) async {
    for (var i = 0; i < times; i++) {
      if (i > 0) await Future<void>.delayed(gap);
      buzz().ignore();
    }
  }
}
