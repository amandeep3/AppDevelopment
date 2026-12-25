/// The options for Act It Out: teams, turn length and rounds.
/// Does not own turn order, scoring or storage.
library;

import '../../core/models/game_settings.dart';

class CharadesSettings extends GameSettings {
  CharadesSettings();

  /// Unknown or out-of-range saved values fall back to the defaults.
  factory CharadesSettings.fromJson(Map<String, dynamic>? json) {
    final settings = CharadesSettings();
    void restore(String key, void Function(int) set) {
      final value = json?[key];
      if (value is! int) return;
      try {
        set(value);
      } on RangeError {
        // Keep the default.
      }
    }

    restore('teams', (v) => settings.teamCount = v);
    restore('seconds', (v) => settings.turnSeconds = v);
    restore('rounds', (v) => settings.rounds = v);
    return settings;
  }

  static const int minTeams = 1;
  static const int maxTeams = 4;
  static const int minSeconds = 30;
  static const int maxSeconds = 180;
  static const int minRounds = 1;
  static const int maxRounds = 5;

  int _teamCount = 2;
  int _turnSeconds = 60;
  int _rounds = 3;

  /// 1 means solo: everyone plays together for one score.
  int get teamCount => _teamCount;
  set teamCount(int value) =>
      _teamCount = GameSettings.inRange(value, minTeams, maxTeams, 'teams');

  int get turnSeconds => _turnSeconds;
  set turnSeconds(int value) => _turnSeconds = GameSettings.inRange(
    value,
    minSeconds,
    maxSeconds,
    'seconds',
  );

  /// Turns each team gets.
  int get rounds => _rounds;
  set rounds(int value) =>
      _rounds = GameSettings.inRange(value, minRounds, maxRounds, 'rounds');

  @override
  Map<String, Object?> toJson() => {
    'teams': _teamCount,
    'seconds': _turnSeconds,
    'rounds': _rounds,
  };
}
