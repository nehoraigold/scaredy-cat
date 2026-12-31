const _separator = ':';
const _minuteAndSecondWidth = 2;
const _padding = '0';

/// Formats [duration] as `h:mm:ss`.
///
/// Sub-second parts are truncated, and hours are not capped (`25:00:00`).
/// Throws [ArgumentError] for a negative duration, because the playback clock
/// never runs backwards and a negative value means a programming error.
String formatDuration(Duration duration) {
  _requireNotNegative(duration);
  return [
    '${duration.inHours}',
    _padded(duration.inMinutes.remainder(Duration.minutesPerHour)),
    _padded(_seconds(duration)),
  ].join(_separator);
}

/// Formats [duration] as `mm:ss` under an hour, and as [formatDuration] from
/// an hour up, so the big countdown stays short for the common case.
///
/// Throws [ArgumentError] for a negative duration, like [formatDuration].
String formatCountdown(Duration duration) {
  _requireNotNegative(duration);
  if (duration.inHours > 0) return formatDuration(duration);
  return [
    _padded(duration.inMinutes),
    _padded(_seconds(duration)),
  ].join(_separator);
}

void _requireNotNegative(Duration duration) {
  if (duration.isNegative) {
    throw ArgumentError.value(duration, 'duration', 'must not be negative');
  }
}

int _seconds(Duration duration) =>
    duration.inSeconds.remainder(Duration.secondsPerMinute);

String _padded(int value) =>
    value.toString().padLeft(_minuteAndSecondWidth, _padding);
