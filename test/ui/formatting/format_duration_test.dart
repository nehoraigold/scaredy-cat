import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';

void main() {
  group('formatDuration', () {
    test('AC-1: zero formats as 0:00:00', () {
      expect(formatDuration(Duration.zero), '0:00:00');
    });

    test('AC-2: pads minutes and seconds but not hours', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
      expect(
        formatDuration(const Duration(minutes: 59, seconds: 59)),
        '0:59:59',
      );
    });

    test('AC-3: exactly one hour, and hours past a day are not capped', () {
      expect(formatDuration(const Duration(hours: 1)), '1:00:00');
      expect(formatDuration(const Duration(hours: 25)), '25:00:00');
    });

    test('AC-4: sub-second parts are truncated, not rounded', () {
      expect(formatDuration(const Duration(milliseconds: 999)), '0:00:00');
      expect(
        formatDuration(const Duration(seconds: 1, milliseconds: 999)),
        '0:00:01',
      );
    });

    test('AC-5: a negative duration throws ArgumentError', () {
      expect(
        () => formatDuration(const Duration(seconds: -1)),
        throwsArgumentError,
      );
    });
  });

  group('formatCountdown', () {
    test('#105 AC-23: mm:ss under an hour, h:mm:ss from an hour up', () {
      const cases = [
        (Duration(seconds: 42), '00:42'),
        (Duration(minutes: 59, seconds: 59), '59:59'),
        (Duration(hours: 1), '1:00:00'),
        (Duration(hours: 1, minutes: 3, seconds: 5), '1:03:05'),
        (Duration.zero, '00:00'),
      ];

      for (final (duration, text) in cases) {
        expect(formatCountdown(duration), text, reason: '$duration');
      }
    });

    test('#105: a negative countdown throws ArgumentError', () {
      expect(
        () => formatCountdown(const Duration(seconds: -1)),
        throwsArgumentError,
      );
    });
  });
}
