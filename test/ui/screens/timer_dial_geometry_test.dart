import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_dial_geometry.dart';

/// Two lines of description at 1x text, with their padding.
const _twoLines = 52.8;

void main() {
  for (final (reason, space, detailsHeight, above, ring, below) in const [
    ('centered', Size(350, 600), _twoLines, 125.0, 350.0, 125.0),
    ('moved up', Size(320, 401), _twoLines, 28.0, 320.0, 53.0),
    ('the least above', Size(320, 329), _twoLines, 16.0, 260.0, 53.0),
    ('at the minimum', Size(320, 300), _twoLines, 16.0, 240.0, 44.0),
    ('never negative', Size(320, 200), _twoLines, 16.0, 240.0, 0.0),
    ('under the minimum', Size(200, 600), _twoLines, 200.0, 200.0, 200.0),
    ('fractional height', Size(350, 400.6), _twoLines, 16.0, 331.0, 53.6),
    ('no details', Size(320, 300), 0.0, 16.0, 268.0, 16.0),
  ]) {
    test('#460 AC-13: $space keeping $detailsHeight is $above / $ring / '
        '$below ($reason)', () {
      final geometry = TimerDialGeometry.fit(
        space,
        detailsHeight: detailsHeight,
      );

      expect(geometry.above, moreOrLessEquals(above));
      expect(geometry.ring, moreOrLessEquals(ring));
      expect(geometry.below, moreOrLessEquals(below));
    });
  }

  for (final (height, above) in [
    (256.0, 16.0),
    (251.0, 11.0),
    (250.6, 10.0),
    (240.0, 0.0),
  ]) {
    test('#460 AC-6: at $height the gap over the smallest ring gives way to '
        '$above, so it never scrolls', () {
      final geometry = TimerDialGeometry.fit(
        Size(320, height),
        detailsHeight: _twoLines,
      );

      expect(geometry.above, above);
      expect(geometry.ring, 240);
      expect(geometry.above + geometry.ring + geometry.below, height);
    });
  }

  for (final (reason, height, above, ring) in [
    ('room for more', 401.0, 28.0, 320.0),
    ('as much as the details leave', 305.0, 12.0, 240.0),
    ('too little for the details', 300.0, 8.0, 240.0),
    ('no room for the ring', 200.0, 8.0, 240.0),
  ]) {
    test('#476: a least gap of 8 at $height puts the $ring ring $above down '
        '($reason)', () {
      final geometry = TimerDialGeometry.fit(
        Size(320, height),
        detailsHeight: _twoLines,
        leastAbove: 8,
      );

      expect(geometry.above, above);
      expect(geometry.ring, ring);
    });
  }

  test('#460: at any height and text scale the parts never add up to a hair '
      'more than the space, and the details get the room they need', () {
    for (final scale in [1.0, 1.15, 1.3, 1.49, 1.7]) {
      final detailsHeight = 44.8 * scale + 8;
      for (var height = 380.0; height < 900; height += 0.37) {
        final geometry = TimerDialGeometry.fit(
          Size(350, height),
          detailsHeight: detailsHeight,
        );

        final reason = '$height at $scale';
        final total = geometry.above + geometry.ring + geometry.below;
        expect(total, lessThanOrEqualTo(height), reason: reason);
        expect(total, moreOrLessEquals(height), reason: reason);
        expect(
          geometry.below,
          greaterThanOrEqualTo(detailsHeight),
          reason: reason,
        );
      }
    }
  });
}
