/// The UTC ISO-8601 format of the times the app saves.
abstract final class UtcTimestamp {
  static String format(DateTime time) => time.toUtc().toIso8601String();

  /// Throws [FormatException] when [text] is not a time in UTC.
  static DateTime parse(String text) {
    final time = DateTime.parse(text);
    if (!time.isUtc) throw FormatException('A saved time must be UTC', text);
    return time;
  }
}
