import 'package:material_ui/material_ui.dart';

import '../screens/about_fade_harness.dart';
import 'golden_surface.dart';
import 'golden_test_case.dart';

const _smallPhone = Size(320, 568);

void main() {
  testGolden(
    '#537 AC-8: About scrolled to the end on a small phone, with the bar: '
    'the build info is not dimmed',
    goldenFile: 'goldens/about_screen_end_bar_small.png',
    surface: _smallPhone,
    pumpState: (tester) async {
      aboutPhone(tester, _smallPhone);
      await openAboutWithBar(tester);
      await scrollAboutToEnd(tester);
      expectBuildInfoAboveBar(tester);
    },
  );

  testGolden(
    '#537 AC-8: About scrolled to the end at 2x text, with the bar: the '
    'build info is not dimmed',
    goldenFile: 'goldens/about_screen_end_bar_2x.png',
    pumpState: (tester) async {
      aboutPhone(tester, goldenSurface, textScale: 2);
      await openAboutWithBar(tester);
      await scrollAboutToEnd(tester);
      expectBuildInfoAboveBar(tester);
    },
  );
}
