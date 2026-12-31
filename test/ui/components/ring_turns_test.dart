import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/ring_turns.dart';

const _box = Rect.fromLTWH(10, 20, 175, 175);

void main() {
  test('#404: a direction starts at 12 o\'clock and runs clockwise', () {
    for (final (position, direction) in const [
      (0.0, Offset(0, -1)),
      (0.25, Offset(1, 0)),
      (0.5, Offset(0, 1)),
      (0.75, Offset(-1, 0)),
    ]) {
      expect(
        RingTurns.direction(position),
        within(distance: 1e-9, from: direction),
      );
    }
  });

  for (final (reason, from, to, turns) in [
    ('clockwise', 0.1, 0.3, 0.2),
    ('counterclockwise', 0.3, 0.1, -0.2),
    ('across 12 o\'clock', 0.95, 0.05, 0.1),
    ('back across 12 o\'clock', 0.05, 0.95, -0.1),
    ('nowhere', 0.4, 0.4, 0.0),
  ]) {
    test('#404: turns go the short way round, $reason, at any distance', () {
      expect(
        RingTurns.between(
          RingTurns.direction(from) * 30,
          RingTurns.direction(to) * 200,
        ),
        closeTo(turns, 1e-9),
      );
    });
  }

  test('#404: a finger on the center turns nothing', () {
    expect(RingTurns.between(Offset.zero, const Offset(3, 4)), 0);
    expect(RingTurns.between(const Offset(3, 4), Offset.zero), 0);
  });

  test('#404: the ring\'s circle scales with its box and stays centered', () {
    final circle = RingGeometry.timer.circleIn(_box);

    expect(circle.center, _box.center);
    expect(circle.width, 163);
    expect(
      RingGeometry.pointOn(circle, 0.25),
      within(distance: 1e-9, from: _box.center + const Offset(81.5, 0)),
    );
  });
}
