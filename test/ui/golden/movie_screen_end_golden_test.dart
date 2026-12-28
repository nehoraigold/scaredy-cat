import 'package:flutter_test/flutter_test.dart';

import '../screens/movie_fade_harness.dart';
import 'golden_test_case.dart';

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testGolden(
    '#294 AC-5: idle Movie scrolled to the end, no bar: no dimmed last row',
    goldenFile: 'goldens/movie_screen_idle_end.png',
    pumpState: (tester) async {
      await openLongMovie(tester);
      await scrollToEnd(tester);
    },
  );

  testGolden(
    '#294 AC-6: idle Movie scrolled to the end, with the bar',
    goldenFile: 'goldens/movie_screen_idle_end_bar.png',
    pumpState: (tester) async {
      await openLongMovie(tester, barShowing: true);
      await scrollToEnd(tester);
    },
  );

  testGolden(
    '#294 AC-7: idle Movie scrolled to the end, with the bar, at 2x text',
    goldenFile: 'goldens/movie_screen_idle_end_bar_2x.png',
    pumpState: (tester) async {
      _useTextScale(tester, 2);
      await openLongMovie(tester, barShowing: true);
      await scrollToEnd(tester);
      expect(
        lastRowRect(tester).bottom,
        lessThanOrEqualTo(fadeRect(tester).top),
      );
    },
  );
}
