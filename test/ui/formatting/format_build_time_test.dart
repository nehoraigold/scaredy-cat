import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/build_info/format_build_time.dart';

void main() {
  test('AC-6: day, month, year, then the 24 h time in UTC', () {
    expect(
      formatBuildTime(DateTime.utc(2026, 12, 27, 8)),
      '27 Dec 2026, 08:00 UTC',
    );
  });

  test('AC-7: the day has no leading zero, the time is zero-padded', () {
    expect(
      formatBuildTime(DateTime.utc(2027, 1, 5, 0, 5)),
      '5 Jan 2027, 00:05 UTC',
    );
    expect(formatBuildTime(DateTime.utc(2027)), '1 Jan 2027, 00:00 UTC');
    expect(
      formatBuildTime(DateTime.utc(2026, 12, 31, 23, 59)),
      '31 Dec 2026, 23:59 UTC',
    );
  });

  test('AC-7: every month has its English abbreviation', () {
    const months = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';
    final formatted = [
      for (var month = 1; month <= 12; month++)
        formatBuildTime(DateTime.utc(2026, month, 1)).split(' ')[1],
    ];

    expect(formatted.join(' '), months);
  });

  test('AC-7: a leap day', () {
    expect(
      formatBuildTime(DateTime.utc(2028, 2, 29, 12)),
      '29 Feb 2028, 12:00 UTC',
    );
  });

  test('a local time is shown in UTC', () {
    final utc = DateTime.utc(2026, 12, 27, 8);

    expect(formatBuildTime(utc.toLocal()), '27 Dec 2026, 08:00 UTC');
  });
}
