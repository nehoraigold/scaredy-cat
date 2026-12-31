/// The `h:mm:ss` time format of the movie data.
abstract final class ClockTime {
  static final _pattern = RegExp(r'^(\d+):(\d+):(\d+)$');

  /// Throws [FormatException] when [text] is not `h:mm:ss`.
  static Duration parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) {
      throw FormatException('A time must be "h:mm:ss"', text);
    }
    return Duration(
      hours: int.parse(match[1]!),
      minutes: int.parse(match[2]!),
      seconds: int.parse(match[3]!),
    );
  }
}
