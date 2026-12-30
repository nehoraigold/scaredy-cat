/// Turns the time left until each upcoming jump scare into the wall-clock
/// moments a background warning fires.
abstract final class BackgroundWarningPlan {
  /// iOS keeps at most 64 pending notifications for an app, and one slot is
  /// kept for the background warning test.
  static const maxPending = 63;

  /// `now + each` for the first [maxPending] positive entries of
  /// [timesUntil], which is soonest first. An entry of zero or less is
  /// dropped, because its warning could only come late.
  static List<DateTime> times(
    List<Duration> timesUntil, {
    required DateTime now,
  }) => timesUntil
      .where((timeUntil) => timeUntil > Duration.zero)
      .take(maxPending)
      .map(now.add)
      .toList(growable: false);

  /// Whether a warning scheduled for [time] has fired by [now]. Compares
  /// whole seconds, because that is when a warning fires.
  static bool hasFired(DateTime time, {required DateTime now}) =>
      _wholeSeconds(now) >= _wholeSeconds(time);

  static int _wholeSeconds(DateTime time) =>
      time.microsecondsSinceEpoch ~/ Duration.microsecondsPerSecond;
}
