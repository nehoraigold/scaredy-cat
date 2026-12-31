import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';

import '../fakes/scare_at.dart';

const _oneMinute = Duration(minutes: 1);

Duration _remaining(Duration scareTime, Duration elapsed) =>
    ScareCountdown.until(scareTime, elapsed: elapsed).remaining;

Duration _millis(int value) => Duration(milliseconds: value);

void main() {
  test('AC-1: a scare at 1:00 with 0:18 elapsed is 42 s away', () {
    expect(_remaining(_oneMinute, seconds(18)), seconds(42));
  });

  test('AC-9: imminent under 10 s, not at exactly 10 s', () {
    bool imminentWith(int left) =>
        ScareCountdown.until(seconds(left), elapsed: Duration.zero).isImminent;

    expect(imminentWith(11), isFalse);
    expect(imminentWith(10), isFalse);
    expect(imminentWith(9), isTrue);
    expect(imminentWith(1), isTrue);
    expect(ScareCountdown.imminentWithin, seconds(10));
  });

  test('AC-13: rounds up to whole seconds and never goes negative', () {
    expect(_remaining(_oneMinute, _millis(59001)), seconds(1));
    expect(_remaining(_oneMinute, _millis(59999)), seconds(1));
    expect(_remaining(_oneMinute, _oneMinute), Duration.zero);
    expect(_remaining(_oneMinute, _millis(60250)), Duration.zero);
    expect(_remaining(_oneMinute, const Duration(hours: 2)), Duration.zero);
  });

  test('AC-14: remaining changes exactly when elapsed whole seconds do', () {
    for (var second = 0; second < 60; second++) {
      final atStart = _remaining(_oneMinute, seconds(second));
      final atEnd = _remaining(_oneMinute, _millis(second * 1000 + 999));

      expect(atEnd, atStart, reason: 'same second $second');
      expect(atStart, seconds(60 - second));
    }
  });

  test('AC-15: a scare at 0:00:00 before start is 0 away and imminent', () {
    final countdown = ScareCountdown.until(
      Duration.zero,
      elapsed: Duration.zero,
    );

    expect(countdown.remaining, Duration.zero);
    expect(countdown.isImminent, isTrue);
  });

  test('sub-microsecond rounding: 1 µs left still reads 1 s', () {
    const left = Duration(microseconds: 1);
    expect(_remaining(_oneMinute, _oneMinute - left), seconds(1));
  });
}
