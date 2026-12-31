import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/playback_range.dart';

import '../fakes/scare_at.dart';

const _range = PlaybackRange(end: Duration(seconds: 100));

void main() {
  group('E-1: canMoveBack and canMoveForward', () {
    final cases = <int, (bool, bool)>{
      0: (false, true),
      1: (true, true),
      99: (true, true),
      100: (true, false),
      101: (true, false),
    };
    for (final MapEntry(key: position, value: (back, forward))
        in cases.entries) {
      test('at $position s back is $back and forward is $forward', () {
        expect(_range.canMoveBack(seconds(position)), back);
        expect(_range.canMoveForward(seconds(position)), forward);
      });
    }
  });

  group('E-1: shift clamps to 0..end', () {
    final cases = <(int, int), int>{
      (0, -30): 0,
      (1, -15): 0,
      (10, -30): 0,
      (50, -15): 35,
      (50, 30): 80,
      (99, 15): 100,
      (100, 30): 100,
      (101, -15): 86,
      (130, -15): 100,
    };
    for (final MapEntry(key: (position, offset), value: expected)
        in cases.entries) {
      test('$position s moved by $offset s is $expected s', () {
        expect(
          _range.shift(seconds(position), seconds(offset)),
          seconds(expected),
        );
      });
    }
  });

  test('#448: clamp keeps a position inside and stops one outside', () {
    expect(_range.clamp(seconds(-1)), Duration.zero);
    expect(_range.clamp(seconds(40)), seconds(40));
    expect(_range.clamp(seconds(101)), seconds(100));
  });

  test('E-1: shift keeps the sub-second phase', () {
    const position = Duration(seconds: 50, milliseconds: 400);

    expect(
      _range.shift(position, seconds(15)),
      const Duration(seconds: 65, milliseconds: 400),
    );
  });

  test('E-1: an empty range never moves forward, and not back from 0', () {
    const range = PlaybackRange.empty;

    expect(range.end, Duration.zero);
    expect(range.canMoveForward(Duration.zero), isFalse);
    expect(range.canMoveForward(seconds(5)), isFalse);
    expect(range.canMoveBack(Duration.zero), isFalse);
    expect(range.shift(Duration.zero, seconds(30)), Duration.zero);
  });

  test('#251 E-10: of(movie) ends at the runtime, else the last scare', () {
    final scares = [seconds(10), seconds(40)];

    expect(
      PlaybackRange.of(movieWithScaresAt('R', scares, runtime: seconds(90)))
          .end,
      seconds(90),
    );
    expect(PlaybackRange.of(movieWithScaresAt('N', scares)).end, seconds(40));
  });
}
