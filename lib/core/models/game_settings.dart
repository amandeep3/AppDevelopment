/// Base for each game's settings. Owns range checking for setters.
/// Does not own storage or any game's own options.
library;

abstract class GameSettings {
  Map<String, Object?> toJson();

  /// Returns [value], or throws if it is outside [min] to [max].
  static int inRange(int value, int min, int max, String name) =>
      RangeError.checkValueInInterval(value, min, max, name);
}
