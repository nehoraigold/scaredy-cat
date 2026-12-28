import 'dart:async';

import 'package:scaredy_cat/data/report_platform_failure.dart';
import 'package:scaredy_cat/domain/screen_wake_lock.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// The platform's screen wake lock, reached through wakelock_plus: a window
/// flag on Android, the idle timer on iOS and the Screen Wake Lock API on the
/// web.
///
/// A screen that sleeps anyway is the same as the setting being off, so a
/// failure is reported and never reaches the viewer.
class WakelockPlusScreenWakeLock implements ScreenWakeLock {
  const WakelockPlusScreenWakeLock({
    Future<void> Function({required bool enable}) toggle = WakelockPlus.toggle,
  }) : _toggle = toggle;

  final Future<void> Function({required bool enable}) _toggle;

  @override
  void keepScreenOn() => _set(enable: true, action: 'keeping the screen on');

  @override
  void allowScreenSleep() =>
      _set(enable: false, action: 'letting the screen sleep');

  // Future.sync also catches a toggle that throws before returning a future,
  // as browsers without the API do.
  void _set({required bool enable, required String action}) => unawaited(
    Future.sync(() => _toggle(enable: enable)).catchError(
      (Object error, StackTrace stack) => reportPlatformFailure(
        error,
        stack,
        library: 'wake lock',
        action: action,
      ),
    ),
  );
}
