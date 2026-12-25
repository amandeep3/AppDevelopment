/// The options for Forehead Guess: round length.
/// Does not own the round itself or storage.
library;

import '../../core/models/game_settings.dart';

class ForeheadSettings extends GameSettings {
  ForeheadSettings();

  /// Unknown saved values fall back to the default.
  factory ForeheadSettings.fromJson(Map<String, dynamic>? json) {
    final settings = ForeheadSettings();
    final seconds = json?['seconds'];
    if (allowedSeconds.contains(seconds)) settings._seconds = seconds as int;
    return settings;
  }

  static const List<int> allowedSeconds = [30, 60, 90];

  int _seconds = 60;

  int get roundSeconds => _seconds;
  set roundSeconds(int value) {
    if (!allowedSeconds.contains(value)) {
      throw ArgumentError.value(value, 'roundSeconds', 'Use $allowedSeconds');
    }
    _seconds = value;
  }

  @override
  Map<String, Object?> toJson() => {'seconds': _seconds};
}
