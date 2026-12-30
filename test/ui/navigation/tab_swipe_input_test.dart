import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../pull_to_refresh_driver.dart';
import '../screens/about_screen_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

final _about = find.byType(AboutScreen);

void main() {
  testWidgets('AC-7: a tab tap slides the content over with the pill, and '
      'tapping the selected tab does nothing', (tester) async {
    await pumpSwipeApp(tester);

    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfMove);
    expect(shownTabs(), ['Movies', 'Settings']);
    expect(screenLeft(tester, 'Settings'), greaterThan(0));
    expect(pillRect(tester), isNot(cellRect(tester, 'Settings')));
    await tester.pump(AppMotion.move - halfMove);
    expectAtRestOn(tester, 'Settings');

    await startSwitchTo(tester, 'Settings');
    expect(await tester.pumpAndSettle(), 1, reason: 'nothing to animate');

    await startSwitchTo(tester, 'Movies');
    await tester.pump(halfMove);
    expect(shownTabs(), ['Movies', 'Settings']);
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-8: vertical and mostly vertical drags scroll the list and '
      'never move the pages', (tester) async {
    await pumpSwipeApp(tester, scrollableMovies);

    await scrollMovies(tester, 300);
    expect(moviesScrollOffset(tester), greaterThan(0));
    expectAtRestOn(tester, 'Movies');

    final before = moviesScrollOffset(tester);
    final gesture = await tester.startGesture(tester.getCenter(swipePages));
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    await gesture.moveBy(const Offset(-400, -10));
    await tester.pump();
    expect(screenLeft(tester, 'Movies'), 0);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(moviesScrollOffset(tester), greaterThan(before));
    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-8: pull to refresh still refreshes and stays on Movies', (
    tester,
  ) async {
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();

    await PullToRefreshDriver.pullAndRelease(tester);
    await PullToRefreshDriver.finishRefresh(tester);

    expect(app.reader.callCount, 2);
    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-10: an edge swipe back from About shows Settings, and a '
      'drag on About never moves the tabs', (tester) async {
    await openAbout(tester);

    await tester.timedDrag(_about, const Offset(-400, 0), AppMotion.move);
    await tester.pumpAndSettle();
    expect(_about, findsOneWidget);

    final edge = tester.getTopLeft(_about) + const Offset(5, 300);
    await tester.timedDragFrom(
      edge,
      Offset(tester.getSize(_about).width * 0.7, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(_about, findsNothing);
    expectAtRestOn(tester, 'Settings');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-11: with $name a swipe never follows the finger and '
        'cuts on release', (tester) async {
      useReduceMotionSetting(tester, setting);
      await pumpSwipeApp(tester);

      var gesture = await holdSwipe(tester, -0.3);
      expect(screenLeft(tester, 'Movies'), 0);
      await gesture.up();
      await tester.pump();
      expectAtRestOn(tester, 'Movies');

      gesture = await holdSwipe(tester, -0.6);
      expect(screenLeft(tester, 'Movies'), 0);
      expect(pillRect(tester), cellRect(tester, 'Movies'));
      await gesture.up();
      await tester.pump();

      expectAtRestOn(tester, 'Settings');
      expect(await tester.pumpAndSettle(), 1, reason: 'no frames left');
    });
  }

  testWidgets('AC-12: a swipe away and back keeps the Movies scroll offset', (
    tester,
  ) async {
    await pumpSwipeApp(tester, scrollableMovies);
    await scrollMovies(tester, 400);
    final offset = moviesScrollOffset(tester);

    await slowSwipe(tester, -0.6);
    await slowSwipe(tester, 0.6);

    expect(moviesScrollOffset(tester), offset);
    expectAtRestOn(tester, 'Movies');
  });
}
