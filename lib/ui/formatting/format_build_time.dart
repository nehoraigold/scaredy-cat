const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a build time as "27 Dec 2026, 08:00 UTC". Always in UTC, so the
/// line reads the same in every time zone.
String formatBuildTime(DateTime time) {
  final utc = time.toUtc();
  final hours = _twoDigits(utc.hour);
  final minutes = _twoDigits(utc.minute);
  return '${utc.day} ${_months[utc.month - 1]} ${utc.year}, '
      '$hours:$minutes UTC';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
