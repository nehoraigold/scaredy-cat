import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_plan.dart';

import '../fakes/scare_at.dart';

final _now = DateTime.utc(2026, 12, 26, 20);

List<Duration> _offsets(int count) => [
  for (var i = 1; i <= count; i++) seconds(i),
];

void main() {
  group('AC-13: BackgroundWarningPlan.times', () {
    test("#355 AC-6: 63 of iOS's 64 slots, one kept for the test", () {
      expect(BackgroundWarningPlan.maxPending, 63);
    });

    test('nothing upcoming plans nothing', () {
      expect(BackgroundWarningPlan.times(const [], now: _now), isEmpty);
    });

    for (final count in [62, 63]) {
      test('$count scares are all planned, at now plus each', () {
        final times = BackgroundWarningPlan.times(_offsets(count), now: _now);

        expect(times, [for (final offset in _offsets(count)) _now.add(offset)]);
      });
    }

    for (final count in [64, 70, 200]) {
      test('#355 AC-6: $count scares plan exactly the 63 soonest', () {
        final times = BackgroundWarningPlan.times(_offsets(count), now: _now);

        expect(times, [for (final offset in _offsets(63)) _now.add(offset)]);
      });
    }
  });

  test('AC-33: zero or negative offsets are dropped', () {
    final times = BackgroundWarningPlan.times([
      seconds(-1),
      Duration.zero,
      seconds(5),
    ], now: _now);

    expect(times, [_now.add(seconds(5))]);
  });

  test('#419 AC-30: a warning has fired from the start of its second', () {
    DateTime at(int milliseconds) =>
        _now.add(Duration(milliseconds: milliseconds));
    bool hasFired({required int now}) =>
        BackgroundWarningPlan.hasFired(at(30800), now: at(now));

    expect(hasFired(now: 29999), isFalse);
    expect(hasFired(now: 30000), isTrue);
    expect(hasFired(now: 30400), isTrue);
    expect(hasFired(now: 30800), isTrue);
    expect(hasFired(now: 45000), isTrue);
  });
}
