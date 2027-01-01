import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/pending_movie_reader.dart';
import 'reader_app_harness.dart';
import 'tab_edge_pull_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

final _quarterMove = AppMotion.move ~/ 4;

/// How far past the nearer end the pages are, in dp, or 0 between the ends.
double _pastEnds(WidgetTester tester) {
  final position = pagePosition(tester);
  return (position - position.clamp(0, 1)).abs() * pageWidth(tester);
}

void main() {
  for (final further in [30.0, -30.0]) {
    testWidgets('AC-12: a touch holds the return, and a drag of $further dp '
        'goes on from there', (tester) async {
      await pumpAtEnd(tester, TabEnd.movies);
      await releasePull(tester, TabEnd.movies, _quarterMove);
      final held = screenLeft(tester, 'Movies');
      expect(held, inExclusiveRange(0, pullFor(200)));

      final finger = await tester.startGesture(tester.getCenter(swipePages));
      await tester.pump(AppMotion.move);
      expect(screenLeft(tester, 'Movies'), isOffset(held));
      await dragDp(tester, finger, further);

      final past = fingerPastEnd(held) + further;
      expect(
        screenLeft(tester, 'Movies'),
        isOffset(past < 0 ? past : pullFor(past)),
      );
      await finger.up();
      await tester.pumpAndSettle();
      expectAtRestOn(tester, 'Movies');
    });
  }

  for (final end in TabEnd.values) {
    for (final wobble in [0.0, 5.0, -5.0]) {
      testWidgets('AC-13: a touch on ${end.tab} that moves $wobble dp lets the '
          'return finish', (tester) async {
        // Nothing but the pages takes a touch on the loading view, so this
        // wobble is a drag; on a list it stays a tap.
        await pumpAppReading(tester, PendingMovieReader());
        await goToEnd(tester, end);
        await releasePull(tester, end, _quarterMove);
        expect(_pastEnds(tester), greaterThan(1));

        final finger = await tester.startGesture(pagesPoint(tester, 0.6, 0.05));
        await dragDp(tester, finger, wobble);
        await finger.up();
        await tester.pump();
        await tester.pump(AppMotion.move);
        await tester.pump();

        expectSlidAt(tester, end.index.toDouble());
        expect(selectedTab(tester), end.index);
      });
    }
  }

  testWidgets('AC-13: a tap on the Movies heading lets the return finish', (
    tester,
  ) async {
    await pumpAtEnd(tester, TabEnd.movies);
    await releasePull(tester, TabEnd.movies, _quarterMove);

    await tester.tapAt(pagesPoint(tester, 0.6, 0.05));
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-14: a tap on the other tab slides on from the pull, and the '
      'pill stays between the cells', (tester) async {
    await pumpAtEnd(tester, TabEnd.movies);
    await releasePull(tester, TabEnd.movies, _quarterMove);
    final pulled = screenLeft(tester, 'Movies');
    expect(pulled, greaterThan(0));

    await startSwitchTo(tester, 'Settings');
    expect(screenLeft(tester, 'Movies'), isOffset(pulled));
    for (var time = Duration.zero; time < AppMotion.move; time += ms(10)) {
      expect(pillPosition(tester), inInclusiveRange(0, 1));
      await tester.pump(ms(10));
    }
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('AC-14: a tap on the same tab leaves the return as it is', (
    tester,
  ) async {
    await pumpAtEnd(tester, TabEnd.movies);
    await releasePull(tester, TabEnd.movies, _quarterMove);

    await startSwitchTo(tester, 'Movies');
    await tester.pump(halfMove - _quarterMove);
    expect(
      screenLeft(tester, 'Movies'),
      isOffset(pullFor(200) * (1 - AppMotion.standard.transform(0.5))),
    );
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-15: quick flings and taps never pull past the limit and end '
      'consistent', (tester) async {
    await pumpAtEnd(tester, TabEnd.movies);
    Future<void> fling(double dx) =>
        tester.fling(swipePages, Offset(dx, 0), 2000);
    final inputs = <Future<void> Function()>[
      () => fling(200),
      () => fling(200),
      () => fling(-200),
      () => fling(-200),
      () => startSwitchTo(tester, 'Movies'),
      () => fling(200),
      () => startSwitchTo(tester, 'Settings'),
      () => fling(-200),
      () => fling(200),
    ];

    for (final input in inputs) {
      await input();
      expect(_pastEnds(tester), lessThan(pullLimit));
      await tester.pump(AppMotion.move ~/ 5);
      expect(_pastEnds(tester), lessThan(pullLimit));
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expectAtRestOn(tester, shownTabs().single);
  });
}
