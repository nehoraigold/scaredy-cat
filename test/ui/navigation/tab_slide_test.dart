import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../screens/movies_screen_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

const _otherTab = {'Movies': 'Settings', 'Settings': 'Movies'};

double _positionOf(String tab) => tab == 'Movies' ? 0 : 1;

/// Pumps the app and brings it to rest on [tab].
Future<void> _pumpAtRestOn(WidgetTester tester, String tab) async {
  await pumpSwipeApp(tester);
  await tapTab(tester, tab);
  expectAtRestOn(tester, tab);
}

void main() {
  testWidgets('AC-1: a tap on Settings slides Movies out to the left with '
      'Settings right behind it, and a tap on Movies slides back', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    final width = pageWidth(tester);

    await slideFor(tester, 'Settings', ms(60));
    expect(shownTabs(), ['Movies', 'Settings']);
    final left = screenLeft(tester, 'Movies');
    expect(isBetween(left, -width, 0), isTrue);
    expect(screenLeft(tester, 'Settings'), moreOrLessEquals(left + width));
    await tester.pump(AppMotion.move);
    expectAtRestOn(tester, 'Settings');

    await slideFor(tester, 'Movies', ms(60));
    expect(shownTabs(), ['Movies', 'Settings']);
    final right = screenLeft(tester, 'Settings');
    expect(isBetween(right, 0, width), isTrue);
    expect(screenLeft(tester, 'Movies'), moreOrLessEquals(right - width));
    await tester.pump(AppMotion.move);
    expectAtRestOn(tester, 'Movies');
  });

  for (final MapEntry(key: from, value: to) in _otherTab.entries) {
    testWidgets('AC-2, AC-3: from $from to $to the pages, pill and labels '
        'follow the standard curve together for 250 ms', (tester) async {
      await _pumpAtRestOn(tester, from);

      await startSwitchTo(tester, to);
      var elapsed = Duration.zero;
      for (final time in [ms(60), ms(125), ms(200)]) {
        await tester.pump(time - elapsed);
        elapsed = time;
        expectSlidAt(
          tester,
          slidePosition(time, from: _positionOf(from), to: _positionOf(to)),
        );
        expect(isLabelBlending(tester, 'Movies'), isTrue);
        expect(isLabelBlending(tester, 'Settings'), isTrue);
      }

      await tester.pump(ms(250) - elapsed);
      expectAtRestOn(tester, to);
      expect(await tester.pumpAndSettle(), 1, reason: 'no frames left');
    });

    testWidgets('AC-4: a tap on $from mid-slide to $to turns around from '
        'where the pages are', (tester) async {
      await _pumpAtRestOn(tester, from);
      await slideFor(tester, to, ms(60));

      final turn = await switchWithoutJump(tester, from);
      await tester.pump(ms(125));
      expectSlidAt(
        tester,
        slidePosition(ms(125), from: turn, to: _positionOf(from)),
      );
      await tester.pump(ms(125));

      expectAtRestOn(tester, from);
    });

    testWidgets('AC-6: a tap on $from while it is shown does nothing', (
      tester,
    ) async {
      await _pumpAtRestOn(tester, from);

      await startSwitchTo(tester, from);

      expectAtRestOn(tester, from);
      expect(await tester.pumpAndSettle(), 1);
    });
  }

  testWidgets('AC-5: a second tap on Settings mid-slide does not restart the '
      'slide', (tester) async {
    await pumpSwipeApp(tester);
    await slideFor(tester, 'Settings', ms(60));

    await startSwitchTo(tester, 'Settings');
    await tester.pump(ms(65));
    expectSlidAt(tester, slidePosition(ms(125)));
    await tester.pump(ms(125));

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('AC-7: Movies keeps its scroll offset and state across a full '
      'slide and a turnaround', (tester) async {
    await pumpSwipeApp(tester, scrollableMovies);
    await scrollMovies(tester, 400);
    final offset = moviesScrollOffset(tester);
    final list = tester.state(moviesScrollable);

    await roundTripThroughSettings(tester);
    expect(moviesScrollOffset(tester), offset);
    expect(tester.state(moviesScrollable), same(list));

    await slideFor(tester, 'Settings', ms(60));
    await tapTab(tester, 'Movies');
    expect(moviesScrollOffset(tester), offset);
    expect(tester.state(moviesScrollable), same(list));
  });

  testWidgets('AC-9: a swipe after a tap slide ends with the tab, pill and '
      'page agreeing', (tester) async {
    await pumpSwipeApp(tester);

    await tapTab(tester, 'Settings');
    await slowSwipe(tester, 0.6);
    expectAtRestOn(tester, 'Movies');
    await slowSwipe(tester, -0.6);
    expectAtRestOn(tester, 'Settings');
  });
}
