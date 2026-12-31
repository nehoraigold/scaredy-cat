/// The phone's vibration motor.
abstract interface class HapticDevice {
  /// True only when this platform certainly can't vibrate. False means it may.
  bool get isUnavailable;

  /// One jump-scare vibration. Fire-and-forget and must not throw.
  void vibrate();
}
