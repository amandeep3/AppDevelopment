/// Turns accelerometer z readings into single tilts. Owns the thresholds and
/// the re-arm rule. Does not own the sensor, or what a tilt means in a game.
library;

enum Tilt { down, up }

class TiltDetector {
  /// In m/s². Flat with the screen up reads about +9.8, screen down -9.8, and
  /// upright about 0. The sensor plugin gives iOS the same signs as Android.
  static const double triggerAt = 7;
  static const double rearmBelow = 3;

  /// Starts unarmed, so a phone lying flat when a round begins does not count.
  bool _armed = false;

  /// Returns a tilt the moment it happens, and null for every other reading.
  Tilt? add(double z) {
    if (z.abs() < rearmBelow) {
      _armed = true;
    } else if (_armed && z.abs() > triggerAt) {
      _armed = false;
      return z < 0 ? Tilt.down : Tilt.up;
    }
    return null;
  }
}
