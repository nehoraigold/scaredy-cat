import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/clock_time.dart';

void main() {
  test('AC-24: parses h:mm:ss, including the boundaries', () {
    expect(ClockTime.parse('0:00:00'), Duration.zero);
    expect(ClockTime.parse('1:35:00'), const Duration(hours: 1, minutes: 35));
    expect(
      ClockTime.parse('9:59:59'),
      const Duration(hours: 9, minutes: 59, seconds: 59),
    );
  });

  test('AC-24: rejects anything that is not h:mm:ss', () {
    for (final text in ['', '95', '1:35', 'abc', '1:xx:03', '-1:00:00']) {
      expect(() => ClockTime.parse(text), throwsFormatException, reason: text);
    }
  });
}
