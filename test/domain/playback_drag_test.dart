import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/playback_drag.dart';
import 'package:scaredy_cat/domain/playback/playback_range.dart';

import '../fakes/long_movies.dart';

final _range = PlaybackRange.of(longMovie);

PlaybackDrag _dragFrom(Duration start) =>
    PlaybackDrag.from(start, range: _range);

/// The position after each of [turns] in a row.
List<Duration> _positions(PlaybackDrag from, List<double> turns) {
  var drag = from;
  return [for (final turn in turns) (drag = drag.turnedBy(turn)).position];
}

void main() {
  test('AC-14: past the end it waits until the drag comes back past it', () {
    final drag = _dragFrom(minutes(50));

    expect(drag.turnedBy(0.75).isAtStop, isTrue);
    expect(_positions(drag, [0.75, -0.1, -0.2]), [
      minutes(100),
      minutes(100),
      minutes(95),
    ]);
  });

  test(
    'AC-14: before the start it waits until the drag comes back past it',
    () {
      final drag = _dragFrom(minutes(50));

      expect(drag.turnedBy(-0.75).isAtStop, isTrue);
      expect(_positions(drag, [-0.75, 0.1, 0.2]), [
        Duration.zero,
        Duration.zero,
        minutes(5),
      ]);
    },
  );

  test('AC-14: several turns past a stop must all be turned back', () {
    final drag = _dragFrom(minutes(50));

    expect(_positions(drag, [1, 1, 1, -1, -1, -0.5, -0.01]), [
      for (var i = 0; i < 6; i++) minutes(100),
      minutes(99),
    ]);
    expect(_positions(_dragFrom(Duration.zero), [-1.5, 1.4, 0.2]), [
      Duration.zero,
      Duration.zero,
      minutes(10),
    ]);
  });

  test('AC-14: arbitrary fractions give whole seconds', () {
    for (final turns in [0.1234567, -0.0987654, 0.333333, -0.0001999]) {
      final position = _dragFrom(
        minutes(50) + const Duration(milliseconds: 730),
      ).turnedBy(turns).position;

      expect(position, Duration(seconds: position.inSeconds), reason: '$turns');
    }
  });

  test('AC-14: with no runtime the end is the last scare', () {
    final drag = PlaybackDrag.from(
      minutes(40),
      range: PlaybackRange.of(endlessMovie),
    ).turnedBy(1);

    expect(drag.position, minutes(50));
    expect(drag.isAtStop, isTrue);
  });

  test('AC-15: before the first move it follows the clock, and not after', () {
    final still = _dragFrom(minutes(20)).startingAt(minutes(20, 30));
    expect(still.position, minutes(20, 30));
    expect(still.hasMoved, isFalse);

    final moved = still.turnedBy(0.01);
    expect(moved.position, minutes(21, 30));
    expect(moved.hasMoved, isTrue);
    expect(moved.startingAt(minutes(25)).position, minutes(21, 30));
  });

  test('AC-15: a turn under a second, either way, is not a move', () {
    for (final turns in [0.0, 0.00015, -0.00015]) {
      final drag = _dragFrom(minutes(20)).turnedBy(turns);

      expect(drag.hasMoved, isFalse, reason: '$turns');
      expect(drag.position, minutes(20), reason: '$turns');
    }
  });

  test('small turns add up to a move', () {
    expect(
      _positions(_dragFrom(minutes(20)), [0.0001, 0.0001]).last,
      minutes(20, 1),
    );
  });

  test('AC-18: dragged back to its start it still counts as moved', () {
    final drag = _dragFrom(minutes(20)).turnedBy(-0.01).turnedBy(0.01);

    expect(drag.position, minutes(20));
    expect(drag.hasMoved, isTrue);
  });

  test('AC-21, AC-22: a start past the end is the end', () {
    expect(_dragFrom(minutes(100, 20)).position, minutes(100));
    expect(
      _dragFrom(minutes(99, 50)).startingAt(minutes(100, 20)).position,
      minutes(100),
    );
  });
}
