import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../fake_system_insets.dart';
import '../screens/settings_area_fade_harness.dart';
import 'golden_test_case.dart';

const _homeIndicator = 34.0;

void main() {
  testGolden(
    '#302 AC-2: a Settings area scrolled to the end, with the bar: the last '
    'card is not dimmed',
    goldenFile: 'goldens/settings_area_end_bar.png',
    pumpState: (tester) async {
      await openLongArea(tester, barShowing: true);
      await scrollAreaToEnd(tester);
      expectLastCardClearOfFade(tester);
    },
  );

  testGolden(
    '#302 AC-5: a Settings area scrolled to the end, no bar: the fade is '
    'only the bottom inset',
    goldenFile: 'goldens/settings_area_end.png',
    pumpState: (tester) async {
      fakeSystemInsets(tester, homeIndicator: _homeIndicator);
      await openLongArea(tester);
      await scrollAreaToEnd(tester);
      expect(areaFadeRect(tester).height, _homeIndicator);
      expect(
        tester.view.physicalSize.height - lastCardRect(tester).bottom,
        moreOrLessEquals(AppSpacing.screenEdge + _homeIndicator),
      );
    },
  );

  testGolden(
    '#302 AC-7: a Settings area scrolled to the end, with the bar, at 2x '
    'text',
    goldenFile: 'goldens/settings_area_end_bar_2x.png',
    pumpState: (tester) async {
      await openLongArea(tester, barShowing: true);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await scrollAreaToEnd(tester);
      expectLastCardClearOfFade(tester);
    },
  );
}
