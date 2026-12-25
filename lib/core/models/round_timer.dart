/// A countdown that can be paused. Owns the time arithmetic only.
/// Does not own ticking, display or app lifecycle (see CountdownView).
library;

/// Returns time elapsed since some fixed moment. Must never go backwards.
typedef ElapsedClock = Duration Function();

class RoundTimer {
  RoundTimer(this.duration, this._clock) {
    if (duration <= Duration.zero) {
      throw ArgumentError.value(duration, 'duration', 'Must be positive');
    }
  }

  final Duration duration;
  final ElapsedClock _clock;
  Duration _used = Duration.zero;
  Duration? _startedAt;

  Duration get remaining {
    final startedAt = _startedAt;
    final running = startedAt == null ? Duration.zero : _clock() - startedAt;
    final left = duration - _used - running;
    return left.isNegative ? Duration.zero : left;
  }

  bool get isFinished => remaining == Duration.zero;
  bool get isRunning => _startedAt != null && !isFinished;

  /// Whole seconds to display, rounded up so 0 only shows at the end.
  int get secondsLeft => (remaining.inMilliseconds / 1000).ceil();

  void start() => _startedAt ??= _clock();

  void pause() {
    final startedAt = _startedAt;
    if (startedAt == null) return;
    _used += _clock() - startedAt;
    _startedAt = null;
  }
}
