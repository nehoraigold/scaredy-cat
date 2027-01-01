import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_edge_pull.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

const _limit = AppMotion.slideOffset;

void main() {
  for (final (distance, pull) in [
    (0.0, 0.0),
    (24.0, 12.0),
    (72.0, 18.0),
    (200.0, 21.4286),
    (1000000.0, 23.9994),
  ]) {
    for (final sign in [1, -1]) {
      test('AC-1: a finger ${sign * distance} dp past the end pulls the pages '
          '${sign * pull} dp, and back', () {
        final pages = TabEdgePull.pagesFor(sign * distance);

        expect(pages, closeTo(sign * pull, 1e-4));
        expect(pages.abs(), lessThan(_limit));
        expect(TabEdgePull.fingerFor(pages), closeTo(sign * distance, 1e-3));
      });
    }
  }

  for (final pull in [_limit, 30.0]) {
    test('AC-1: a pull of $pull dp, which no finger gives, is a finite '
        'finger distance on the same side', () {
      final finger = TabEdgePull.fingerFor(pull);

      expect(finger, allOf(isPositive, lessThan(double.infinity)));
      expect(TabEdgePull.fingerFor(-pull), -finger);
    });
  }
}
