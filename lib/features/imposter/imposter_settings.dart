/// The options for Odd One Out: mode and discussion length.
/// Does not own the round rules or storage.
library;

import '../../core/models/game_settings.dart';

enum ImposterMode {
  /// The imposter gets a similar word and is not told.
  twist,

  /// The imposter is told they have no word.
  classic,
}

class ImposterSettings extends GameSettings {
  ImposterSettings();

  /// Unknown or out-of-range saved values fall back to the defaults.
  factory ImposterSettings.fromJson(Map<String, dynamic>? json) {
    final settings = ImposterSettings();
    settings._mode =
        ImposterMode.values.asNameMap()[json?['mode']] ?? settings._mode;
    final minutes = json?['minutes'];
    if (minutes is int && minutes >= minMinutes && minutes <= maxMinutes) {
      settings._minutes = minutes;
    }
    return settings;
  }

  static const int minMinutes = 1;
  static const int maxMinutes = 10;

  ImposterMode _mode = ImposterMode.twist;
  int _minutes = 3;

  // Every setting is a private field with a getter and setter, by project rule.
  // ignore: unnecessary_getters_setters
  ImposterMode get mode => _mode;
  set mode(ImposterMode value) => _mode = value;

  int get discussionMinutes => _minutes;
  set discussionMinutes(int value) =>
      _minutes = GameSettings.inRange(value, minMinutes, maxMinutes, 'minutes');

  @override
  Map<String, Object?> toJson() => {'mode': _mode.name, 'minutes': _minutes};
}
