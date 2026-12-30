import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/pending_movie_reader.dart';
import 'reader_app_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

void main() {
  for (final (dragged, tab) in [
    (-0.3, 'Movies'),
    (-0.7, 'Movies'),
    (-0.3, 'Settings'),
  ]) {
    testWidgets('E-1: a tap on $tab wins over a finger holding the pages at '
        '$dragged', (tester) async {
      await pumpSwipeApp(tester);
      final finger = await holdSwipe(tester, dragged);
      expectSlidAt(tester, -dragged);

      final from = await switchWithoutJump(tester, tab);
      await dragOn(tester, finger, 0.2);
      await tester.pump(ms(125));
      final to = tab == 'Movies' ? 0.0 : 1.0;
      expectSlidAt(tester, slidePosition(ms(125), from: from, to: to));
      await finger.up();
      await tester.pumpAndSettle();
      expectAtRestOn(tester, tab);

      await slowSwipe(tester, tab == 'Movies' ? -0.6 : 0.6);
      expectAtRestOn(tester, tab == 'Movies' ? 'Settings' : 'Movies');
    });
  }

  for (final tab in tabScreens.keys) {
    testWidgets('E-2: a tap on $tab slides on from a slide to Settings that a '
        'finger holds', (tester) async {
      await pumpSwipeApp(tester);
      await slideFor(tester, 'Settings', ms(60));
      final held = pagePosition(tester);
      // On the heading, so lifting the finger taps nothing.
      final finger = await tester.startGesture(pagesPoint(tester, 0.6, 0.05));
      await tester.pump(AppMotion.move);
      expectSlidAt(tester, held);

      await switchWithoutJump(tester, tab);
      await tester.pump(AppMotion.move);
      expectAtRestOn(tester, tab);
      await finger.up();
      await tester.pumpAndSettle();

      expectAtRestOn(tester, tab);
    });
  }

  testWidgets('E-3: a plain touch on the loading view holds an early slide, '
      'which then finishes', (tester) async {
    await pumpAppReading(tester, PendingMovieReader());
    await slideFor(tester, 'Settings', ms(20));
    final held = pagePosition(tester);
    expect(held, lessThan(0.5));

    final finger = await tester.startGesture(pagesPoint(tester, 0.3, 0.5));
    await tester.pump(AppMotion.move);
    expectSlidAt(tester, held);
    await finger.up();
    await tester.pump();
    await tester.pump(AppMotion.move);

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('E-4: scrolling Movies mid-slide scrolls the list and lets the '
      'slide finish', (tester) async {
    await pumpSwipeApp(tester, scrollableMovies);
    final offset = moviesScrollOffset(tester);
    await slideFor(tester, 'Settings', ms(20));

    final finger = await tester.startGesture(pagesPoint(tester, 0.3, 0.5));
    await finger.moveBy(const Offset(0, -40));
    await tester.pump();
    await finger.moveBy(const Offset(0, -100));
    await tester.pump();
    expect(moviesScrollOffset(tester), greaterThan(offset));
    await finger.up();
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Settings');
  });

  for (final (grabbedAt, dragged, tab) in [
    (ms(20), -0.4, 'Settings'),
    (ms(60), 0.3, 'Movies'),
  ]) {
    testWidgets('E-5: a slide to Settings grabbed at $grabbedAt and dragged '
        'by $dragged settles on $tab', (tester) async {
      await pumpSwipeApp(tester);
      await slideFor(tester, 'Settings', grabbedAt);
      final grabbed = pagePosition(tester);

      final finger = await tester.startGesture(tester.getCenter(swipePages));
      await dragOn(tester, finger, dragged);
      expectSlidAt(tester, grabbed - dragged);
      await finger.up();
      await tester.pumpAndSettle();

      expectAtRestOn(tester, tab);
    });
  }

  testWidgets('E-5: a slide grabbed past half and flung toward Movies settles '
      'on Movies', (tester) async {
    await pumpSwipeApp(tester);
    await slideFor(tester, 'Settings', ms(125));

    await tester.fling(swipePages, const Offset(80, 0), 1000);
    expect(pagePosition(tester), greaterThan(0.5));
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('E-6: a cancelled touch that only held a slide lets it finish', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    await slideFor(tester, 'Settings', ms(20));

    final finger = await tester.startGesture(tester.getCenter(swipePages));
    await finger.cancel();
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('E-6: a cancelled drag of a grabbed slide settles on the '
      'selected tab', (tester) async {
    await pumpSwipeApp(tester);
    await slideFor(tester, 'Settings', ms(60));

    final finger = await tester.startGesture(tester.getCenter(swipePages));
    await dragOn(tester, finger, 0.3);
    await finger.cancel();
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Settings');
  });
}
