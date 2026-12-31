/// A monotonic stopwatch that also counts time the device slept while it ran.
///
/// [Stopwatch] stops advancing while the device is suspended (Android's
/// `CLOCK_MONOTONIC`, the iOS uptime clock), but the wall clock keeps going.
/// Wall-clock time beyond the stopwatch's, past [_sleepThreshold], counts as
/// sleep. The threshold ignores clock slew, and a wall clock set back is
/// ignored, so [elapsed] never decreases.
class SleepAwareStopwatch {
  SleepAwareStopwatch({Stopwatch? stopwatch, this._now = DateTime.now})
    : _stopwatch = stopwatch ?? Stopwatch() {
    _anchor();
  }

  static const _sleepThreshold = Duration(seconds: 1);

  final Stopwatch _stopwatch;
  final DateTime Function() _now;
  Duration _slept = Duration.zero;
  late DateTime _wallAnchor;
  late Duration _monotonicAnchor;

  bool get isRunning => _stopwatch.isRunning;

  Duration get elapsed {
    if (isRunning) _catchUpOnSleep();
    return _stopwatch.elapsed + _slept;
  }

  void start() {
    if (isRunning) return;
    _stopwatch.start();
    _anchor();
  }

  /// Counts sleep before the stop first, so sleep while stopped never counts.
  void stop() {
    if (!isRunning) return;
    _catchUpOnSleep();
    _stopwatch.stop();
  }

  void reset() {
    _stopwatch.reset();
    _slept = Duration.zero;
    _anchor();
  }

  void _catchUpOnSleep() {
    final wallTime = _now().difference(_wallAnchor);
    final gap = wallTime - (_stopwatch.elapsed - _monotonicAnchor);
    if (gap > _sleepThreshold) _slept += gap;
    if (gap.abs() > _sleepThreshold) _anchor();
  }

  void _anchor() {
    _wallAnchor = _now();
    _monotonicAnchor = _stopwatch.elapsed;
  }
}
