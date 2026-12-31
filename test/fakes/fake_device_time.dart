import 'package:clock/clock.dart';
import 'package:scaredy_cat/data/playback/sleep_aware_stopwatch.dart';

/// Device time on top of fake time (`fakeAsync`), whose wall clock a test can
/// move apart from the monotonic clock, as when the device sleeps.
///
/// Use it inside `fakeAsync`, where `clock` is the fake clock.
class FakeDeviceTime {
  Duration _wallShift = Duration.zero;

  /// The wall clock moves on by [duration] while the monotonic clock stands
  /// still.
  void sleep(Duration duration) => _wallShift += duration;

  /// Someone sets the wall clock by [offset], which may be negative.
  void setWallClockBy(Duration offset) => _wallShift += offset;

  SleepAwareStopwatch stopwatch() => SleepAwareStopwatch(
    stopwatch: clock.stopwatch(),
    now: () => clock.now().add(_wallShift),
  );
}
