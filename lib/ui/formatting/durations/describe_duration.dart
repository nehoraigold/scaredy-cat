/// Says [duration] in words for screen readers: "42 seconds",
/// "1 minute 5 seconds", "1 hour 3 minutes". Zero parts are left out, and
/// [Duration.zero] reads "0 seconds".
///
/// Sub-second parts are truncated. Throws [ArgumentError] for a negative
/// duration, because a countdown never goes below zero.
String describeDuration(Duration duration) {
  if (duration.isNegative) {
    throw ArgumentError.value(duration, 'duration', 'must not be negative');
  }
  final parts = [
    _counted(duration.inHours, 'hour'),
    _counted(duration.inMinutes.remainder(Duration.minutesPerHour), 'minute'),
    _counted(duration.inSeconds.remainder(Duration.secondsPerMinute), 'second'),
  ].nonNulls;
  return parts.isEmpty ? '0 seconds' : parts.join(' ');
}

String? _counted(int count, String unit) => switch (count) {
  0 => null,
  1 => '1 $unit',
  _ => '$count ${unit}s',
};
