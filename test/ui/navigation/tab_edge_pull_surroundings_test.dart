import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/platform_call_recorder.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_edge_pull_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

void main() {
  for (final end in TabEnd.values) {
    testWidgets('AC-21: with search open a drag toward ${end.tab} moves '
        'nothing', (tester) async {
      await pumpAtEnd(tester, TabEnd.movies);
      await tester.tap(searchButton);
      await tester.pumpAndSettle();

      final finger = await holdPull(tester, end);
      expect(screenLeft(tester, 'Movies'), 0);
      await finger.up();
      await tester.pumpAndSettle();

      expect(screenLeft(tester, 'Movies'), 0);
      expect(shownTabs(), ['Movies']);
    });

    testWidgets('AC-21: opening search while ${end.tab} is pulled shows '
        'Movies at rest', (tester) async {
      await pumpAtEnd(tester, end);
      final finger = await holdPull(tester, end);

      await tester.tap(searchButton);
      await tester.pumpAndSettle();
      expect(screenLeft(tester, 'Movies'), 0);
      expect(shownTabs(), ['Movies']);

      await finger.up();
      await tester.pumpAndSettle();
      expect(screenLeft(tester, 'Movies'), 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('AC-22: a mostly vertical drag scrolls the list and pulls '
      'nothing, and a pull keeps the scroll offset', (tester) async {
    await pumpSwipeApp(tester, scrollableMovies);

    final finger = await tester.startGesture(tester.getCenter(swipePages));
    for (var step = 0; step < 4; step++) {
      await finger.moveBy(const Offset(15, -40));
      await tester.pump();
      expect(screenLeft(tester, 'Movies'), 0);
    }
    await finger.up();
    await tester.pumpAndSettle();
    final scrolled = moviesScrollOffset(tester);
    expect(scrolled, greaterThan(0));

    final pull = await holdPull(tester, TabEnd.movies);
    expect(screenLeft(tester, 'Movies'), isOffset(pullFor(200)));
    await pull.up();
    await tester.pumpAndSettle();

    expect(moviesScrollOffset(tester), scrolled);
    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-23: pulling, reversing, releasing and flinging past the ends '
      'makes no haptic or sound', (tester) async {
    final app = await pumpSwipeApp(tester);
    final calls = PlatformCallRecorder.start(tester);

    for (final end in TabEnd.values) {
      await goToEnd(tester, end);
      final finger = await holdPull(tester, end);
      await dragDp(tester, finger, -end.outward * 150);
      await finger.up();
      await tester.pumpAndSettle();
      await flingPages(tester, end.outward * 200, 1000);
      expectAtRestOn(tester, end.tab);
    }

    expect(calls.haptics, isEmpty);
    expect(calls.sounds, 0);
    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
  });

  testWidgets('AC-24: a pull grabbed after the pages doubled in width stays '
      'under the limit', (tester) async {
    await pumpAtEnd(tester, TabEnd.movies);
    await releasePull(tester, TabEnd.movies, ms(10));

    tester.view.physicalSize = Size(
      tester.view.physicalSize.width * 2,
      tester.view.physicalSize.height,
    );
    addTearDown(tester.view.reset);
    await tester.pump();
    expect(screenLeft(tester, 'Movies'), greaterThan(pullLimit));
    final finger = await holdPull(tester, TabEnd.movies, distance: 40);

    expect(screenLeft(tester, 'Movies'), inExclusiveRange(0, pullLimit));
    await finger.up();
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Movies');
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-24: replacing the shell during a return disposes cleanly', (
    tester,
  ) async {
    await pumpAtEnd(tester, TabEnd.movies);
    await releasePull(tester, TabEnd.movies, ms(60));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(AppMotion.move);

    expect(tester.takeException(), isNull);
  });
}
