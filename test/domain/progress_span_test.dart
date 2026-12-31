import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/progress_span.dart';

import '../fakes/scare_at.dart';

ProgressSpan _spanOf(List<Duration> scares, {Duration? runtime}) =>
    ProgressSpan.of(movieWithScaresAt('A', scares, runtime: runtime));

void main() {
  test('AC-1: with a runtime, the span ends at the runtime', () {
    final span = _spanOf([seconds(10), seconds(40)], runtime: seconds(100));

    expect(span.end, seconds(100));
  });

  test('AC-2: with a runtime, progress is elapsed / runtime', () {
    final span = _spanOf([seconds(10), seconds(40)], runtime: seconds(100));

    expect(span.at(seconds(50)), 0.5);
    expect(span.at(seconds(40)), 0.4);
  });

  test('AC-3: with no runtime, the span ends at the last scare', () {
    final span = _spanOf([seconds(40), seconds(10)]);

    expect(span.end, seconds(40));
    expect(span.at(seconds(20)), 0.5);
    expect(span.at(seconds(40)), 1.0);
  });

  test('EC-1: a runtime before the last scare ends at the last scare', () {
    final span = _spanOf([seconds(10), seconds(40)], runtime: seconds(20));

    expect(span.end, seconds(40));
    expect(span.at(seconds(20)), lessThan(1));
    expect(span.at(seconds(40)), 1.0);
  });

  test('EC-2: a runtime and no scares runs from 0 to the runtime', () {
    final span = _spanOf([], runtime: seconds(100));

    expect(span.at(Duration.zero), 0.0);
    expect(span.at(seconds(100)), 1.0);
  });

  test('EC-3: no scares and no runtime is full, never NaN', () {
    for (final span in [_spanOf([]), ProgressSpan.empty]) {
      expect(span.end, Duration.zero);
      expect(span.at(Duration.zero), 1.0);
      expect(span.at(seconds(5)), 1.0);
      expect(span.at(seconds(-5)), 1.0);
    }
  });

  test('EC-4: progress is clamped to 0..1', () {
    final span = _spanOf([seconds(60)], runtime: seconds(120));

    expect(span.at(const Duration(microseconds: -1)), 0.0);
    expect(span.at(seconds(-30)), 0.0);
    expect(span.at(seconds(180)), 1.0);
  });

  test('EC-5: a zero runtime runs the bar to the last scare', () {
    final span = _spanOf([seconds(40)], runtime: Duration.zero);

    expect(span.end, _spanOf([seconds(40)]).end);
  });

  test('#105 AC-20: a last scare at zero is full', () {
    expect(_spanOf([Duration.zero]).at(Duration.zero), 1.0);
    expect(_spanOf([Duration.zero]).at(seconds(5)), 1.0);
  });
}
