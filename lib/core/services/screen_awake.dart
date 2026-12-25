/// Keeps the screen on during a game. Wraps the plugin so tests can skip it.
/// Does not decide when a game is running.
library;

import 'package:wakelock_plus/wakelock_plus.dart';

abstract interface class ScreenAwake {
  Future<void> set({required bool on});
}

class WakelockScreenAwake implements ScreenAwake {
  @override
  Future<void> set({required bool on}) => WakelockPlus.toggle(enable: on);
}
