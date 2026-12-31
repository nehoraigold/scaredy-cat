/// Formats a movie's [runtime] as "1 h 52 min", "2 h" or "45 min".
///
/// Seconds are truncated. Throws [ArgumentError] under 1 minute, because
/// callers treat such a runtime as missing and never format it.
String formatRuntime(Duration runtime) {
  if (runtime < const Duration(minutes: 1)) {
    throw ArgumentError.value(runtime, 'runtime', 'must be at least 1 minute');
  }
  final hours = runtime.inHours;
  final minutes = runtime.inMinutes.remainder(Duration.minutesPerHour);
  return [if (hours > 0) '$hours h', if (minutes > 0) '$minutes min'].join(' ');
}
