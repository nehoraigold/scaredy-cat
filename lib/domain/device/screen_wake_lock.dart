/// Keeps the display from sleeping while the viewer isn't touching it.
abstract interface class ScreenWakeLock {
  /// Fire-and-forget and must not throw.
  void keepScreenOn();

  /// Fire-and-forget and must not throw.
  void allowScreenSleep();
}
