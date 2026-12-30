/// When a playing movie started by the wall clock. It stays put while the
/// movie plays and shifts when the viewer moves playback.
abstract final class MovieStart {
  /// A smaller shift is the playback and wall clocks drifting apart, not a
  /// seek, and is below a notification's precision.
  static const seekTolerance = Duration(seconds: 1);

  static DateTime of(Duration position, {required DateTime now}) =>
      now.subtract(position);

  static bool isSame(DateTime start, DateTime other) =>
      other.difference(start).abs() < seekTolerance;
}
