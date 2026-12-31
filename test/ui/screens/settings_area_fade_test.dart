import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_aware_bottom_fade.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'about_screen_harness.dart';
import 'movie_fade_harness.dart' as movie;
import 'settings_area_fade_harness.dart';

const _phone = Size(360, 640);

void main() {
  testWidgets('#302 AC-1: with the bar, scrolled to the end, the last card '
      'ends above the fade', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);
    await scrollAreaToEnd(tester);

    expectLastCardClearOfFade(tester);
    expect(
      areaFadeRect(tester).top - lastCardRect(tester).bottom,
      moreOrLessEquals(AppSpacing.screenEdge),
    );
  });

  testWidgets('#302 AC-3: with the bar, at the end, the fade is the bar '
      'area', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);
    await scrollAreaToEnd(tester);

    final barArea = areaBarArea(tester);
    expect(barArea, greaterThan(0));
    expect(areaFadeRect(tester).height, barArea);
    expect(areaFadeRect(tester).height, lessThan(AppSizes.bottomFadeHeight));
  });

  testWidgets('#302 AC-4: with no bar, at the top, the fade is full height', (
    tester,
  ) async {
    usePhone(tester, _phone);
    await openLongArea(tester);

    expect(areaFadeRect(tester).height, AppSizes.bottomFadeHeight);
  });

  testWidgets('#302 AC-6: at the end with the bar, the fade matches Movie\'s', (
    tester,
  ) async {
    usePhone(tester, _phone);
    final movieApp = await movie.openLongMovie(tester, barShowing: true);
    await movie.scrollToEnd(tester);
    final movieFadeHeight = movie.fadeRect(tester).height;
    await movieApp.unmount(tester);

    await openLongArea(tester, barShowing: true);
    await scrollAreaToEnd(tester);

    expect(areaFadeRect(tester).height, movieFadeHeight);
  });

  testWidgets('#302 AC-8: at 2x text the last card still ends above the '
      'fade', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);
    final barAreaAt1x = areaBarArea(tester);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await scrollAreaToEnd(tester);

    expect(areaBarArea(tester), greaterThan(barAreaAt1x));

    expectLastCardClearOfFade(tester);
    expect(areaFadeRect(tester).height, areaBarArea(tester));
  });

  testWidgets('#302 R-1: About keeps the fixed fade', (tester) async {
    await openAbout(tester);

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(ScrollAwareBottomFade), findsNothing);
  });
}
