/// Measures how long a movie has been playing.
abstract interface class PlaybackClock {
  /// Total running time since the last reset. Excludes paused time, and
  /// includes time the device slept or the app was suspended while running.
  Duration get elapsed;

  bool get isRunning;

  /// A broadcast stream that emits [elapsed] periodically while running and
  /// stays silent while paused.
  Stream<Duration> get ticks;

  /// Does nothing if already running.
  void start();

  /// Does nothing if not running.
  void pause();

  /// Pauses and sets [elapsed] to zero.
  void reset();

  /// Sets [elapsed] to [position] without changing [isRunning], and keeps
  /// measuring from there. Emits no tick. Throws [ArgumentError] if
  /// [position] is negative.
  void seekTo(Duration position);

  Future<void> dispose();
}
