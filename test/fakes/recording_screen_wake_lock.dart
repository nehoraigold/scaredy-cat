import 'package:scaredy_cat/domain/device/screen_wake_lock.dart';

/// Records each call in order: true for keepScreenOn, false for
/// allowScreenSleep.
class RecordingScreenWakeLock implements ScreenWakeLock {
  final calls = <bool>[];

  /// Whether the last call kept the screen on.
  bool get isHeld => calls.isNotEmpty && calls.last;

  @override
  void keepScreenOn() => calls.add(true);

  @override
  void allowScreenSleep() => calls.add(false);
}
