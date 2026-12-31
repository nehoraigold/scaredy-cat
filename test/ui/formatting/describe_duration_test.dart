import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/durations/describe_duration.dart';

void main() {
  test('AC-8: says the time in words, singular and plural', () {
    const cases = [
      (Duration(seconds: 42), '42 seconds'),
      (Duration(seconds: 1), '1 second'),
      (Duration(minutes: 1, seconds: 5), '1 minute 5 seconds'),
      (Duration(minutes: 2), '2 minutes'),
      (Duration(hours: 1, minutes: 3), '1 hour 3 minutes'),
      (Duration(hours: 1), '1 hour'),
      (Duration(hours: 2, minutes: 1, seconds: 1), '2 hours 1 minute 1 second'),
    ];

    for (final (duration, words) in cases) {
      expect(describeDuration(duration), words, reason: '$duration');
    }
  });

  test('AC-8: zero reads 0 seconds', () {
    expect(describeDuration(Duration.zero), '0 seconds');
  });

  test('sub-second parts are truncated, and negative throws', () {
    expect(describeDuration(const Duration(milliseconds: 999)), '0 seconds');
    expect(
      () => describeDuration(const Duration(seconds: -1)),
      throwsArgumentError,
    );
  });
}
