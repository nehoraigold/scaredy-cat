import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_edge_pull_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

/// Where everything around the pages is, and how the tabs look.
List<Object?> _surroundings(WidgetTester tester) => [
  for (final part in [
    nowPlayingBar,
    find.byType(GlassTabBar),
    searchButton,
    find.byType(ScreenBackground),
    find.byType(BottomFade),
    for (final tab in tabScreens.keys) inBar(find.text(tab)),
  ])
    tester.getRect(part),
  pillRect(tester),
  for (final tab in tabScreens.keys)
    tester.widget<Text>(inBar(find.text(tab))).style,
  selectedTab(tester),
];

void main() {
  testWidgets('AC-2: past Movies the content follows the finger less the '
      'farther it goes', (tester) async {
    await pumpAtEnd(tester, TabEnd.movies);

    final finger = await holdPull(tester, TabEnd.movies, distance: 24);
    expect(screenLeft(tester, 'Movies'), isOffset(12));
    await dragDp(tester, finger, 48);
    expect(screenLeft(tester, 'Movies'), isOffset(18));
    await dragDp(tester, finger, 128);
    expect(screenLeft(tester, 'Movies'), isOffset(21.43));
    expect(shownTabs(), ['Movies']);

    await finger.up();
  });

  testWidgets('AC-2: a move of 8 dp from rest moves nothing', (tester) async {
    await pumpAtEnd(tester, TabEnd.movies);

    final finger = await holdPull(tester, TabEnd.movies, distance: 8);
    expect(screenLeft(tester, 'Movies'), 0);

    await finger.cancel();
  });

  testWidgets('AC-3: past Settings the content follows the finger left', (
    tester,
  ) async {
    await pumpAtEnd(tester, TabEnd.settings);

    final finger = await holdPull(tester, TabEnd.settings);
    expect(screenLeft(tester, 'Settings'), isOffset(-21.43));
    expect(shownTabs(), ['Settings']);

    await finger.up();
  });

  for (final end in TabEnd.values) {
    final tab = end.tab;

    testWidgets('AC-4: while $tab is pulled, the bars, pill, labels, '
        'background and fade stay as they are', (tester) async {
      await playThenLeave(tester);
      await goToEnd(tester, end);
      final before = _surroundings(tester);

      final finger = await holdPull(tester, end);
      expect(pullAt(tester, end), isOffset(pullFor(200)));
      expect(_surroundings(tester), before);

      await finger.up();
    });

    testWidgets('AC-5: a released pull on $tab returns to rest over the move '
        'without overshoot', (tester) async {
      await pumpAtEnd(tester, end);

      await releasePull(tester, end, halfMove);
      expect(
        pullAt(tester, end),
        isOffset(pullFor(200) * (1 - AppMotion.standard.transform(0.5))),
      );
      await tester.pump(halfMove);
      expectAtRestOn(tester, tab);
      expect(await tester.pumpAndSettle(), 1, reason: 'no frames left');

      await (await holdPull(tester, end)).up();
      expectOnlyShrinks(await sampleReturn(tester, end));
      expectAtRestOn(tester, tab);
    });

    for (final speed in [1000.0, 5000.0]) {
      testWidgets('AC-6: a fling past $tab at $speed dp/s gives less than the '
          'limit and returns', (tester) async {
        await pumpAtEnd(tester, end);

        await tester.fling(swipePages, Offset(end.outward * 200, 0), speed);
        expect(pullAt(tester, end), inExclusiveRange(0, pullLimit));
        expectOnlyShrinks(await sampleReturn(tester, end));
        await tester.pumpAndSettle();

        expectAtRestOn(tester, tab);
      });
    }

    testWidgets('AC-7: a pull on $tab that the system cancels returns to '
        'rest', (tester) async {
      await pumpAtEnd(tester, end);
      final finger = await holdPull(tester, end);

      await finger.cancel();
      expectOnlyShrinks(await sampleReturn(tester, end));

      await tester.pumpAndSettle();
      expectAtRestOn(tester, tab);
    });
  }
}
