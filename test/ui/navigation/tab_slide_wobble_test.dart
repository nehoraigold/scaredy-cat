import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/pending_movie_reader.dart';
import 'reader_app_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

/// Touches the Movies part of the pages, where nothing else takes the touch
/// while Movies loads, moves [dx] dp sideways and lifts.
Future<void> _wobble(WidgetTester tester, double dx) async {
  final finger = await tester.startGesture(pagesPoint(tester, 0.3, 0.5));
  await finger.moveBy(Offset(dx, 0));
  await tester.pump();
  await finger.up();
  await _waitOutSlide(tester);
}

/// The loading dots never settle, so this pumps past the slide instead.
Future<void> _waitOutSlide(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  for (final dx in [-1.0, 1.0, -AppSizes.tabSwipeSlop, AppSizes.tabSwipeSlop]) {
    testWidgets('AC-1: a touch that wobbles $dx dp on the loading view lets an '
        'early slide to Settings finish', (tester) async {
      await pumpAppReading(tester, PendingMovieReader());
      await slideFor(tester, 'Settings', ms(20));
      expect(pagePosition(tester), lessThan(0.5));

      await _wobble(tester, dx);

      expectAtRestOn(tester, 'Settings');
    });

    testWidgets('AC-2: a touch that wobbles $dx dp lets a swipe settle on '
        'Settings', (tester) async {
      await pumpAppReading(tester, PendingMovieReader());
      await tester.fling(swipePages, const Offset(-80, 0), 1000);
      await tester.pump();
      await tester.pump(ms(20));
      expect(pagePosition(tester), lessThan(0.5));

      await _wobble(tester, dx);

      expectAtRestOn(tester, 'Settings');
    });
  }

  for (final dx in [-40.0, 40.0]) {
    testWidgets('AC-3: a deliberate $dx dp drag early in a slide moves the '
        'pages and settles on the nearer tab', (tester) async {
      await pumpAppReading(tester, PendingMovieReader());
      await slideFor(tester, 'Settings', ms(30));
      final grabbed = pagePosition(tester);
      expect(grabbed, lessThan(0.4));

      final finger = await tester.startGesture(pagesPoint(tester, 0.3, 0.5));
      await dragOn(tester, finger, dx / pageWidth(tester));
      expectSlidAt(tester, grabbed - dx / pageWidth(tester));
      await finger.up();
      await _waitOutSlide(tester);

      expect(selectedTab(tester), 0);
      expectSlidAt(tester, 0);
    });
  }

  testWidgets('AC-3: the pages follow the finger even within a wobble', (
    tester,
  ) async {
    await pumpAppReading(tester, PendingMovieReader());
    await slideFor(tester, 'Settings', ms(30));
    final grabbed = pagePosition(tester);

    final finger = await tester.startGesture(pagesPoint(tester, 0.3, 0.5));
    await finger.moveBy(const Offset(-4, 0));
    await tester.pump();

    expectSlidAt(tester, grabbed + 4 / pageWidth(tester));
    await finger.up();
    await _waitOutSlide(tester);
  });
}
