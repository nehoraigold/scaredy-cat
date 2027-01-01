import 'package:flutter_test/flutter_test.dart';

import 'tab_edge_pull_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

/// Flings a finger already on the pages by [dx] dp at [speed] dp/s.
Future<void> _flingOn(
  WidgetTester tester,
  TestGesture finger,
  double dx,
  double speed,
) async {
  const steps = 10;
  final step = Duration(
    microseconds: (dx.abs() / steps / speed * Duration.microsecondsPerSecond)
        .round(),
  );
  var time = const Duration(seconds: 1);
  for (var moved = 0; moved < steps; moved++) {
    await finger.moveBy(Offset(dx / steps, 0), timeStamp: time += step);
  }
  await finger.up(timeStamp: time);
  await tester.pump();
}

void main() {
  testWidgets('AC-8: reversing unwinds the pull, then moves the pages 1:1', (
    tester,
  ) async {
    await pumpAtEnd(tester, TabEnd.movies);
    final finger = await holdPull(tester, TabEnd.movies);

    await dragDp(tester, finger, -150);
    expect(screenLeft(tester, 'Movies'), isOffset(16.22));
    await dragDp(tester, finger, -50);
    expect(screenLeft(tester, 'Movies'), isOffset(0));
    expect(shownTabs(), ['Movies']);
    await dragDp(tester, finger, -40);
    expect(screenLeft(tester, 'Movies'), isOffset(-40));
    expect(pillPosition(tester), atPosition(40 / pageWidth(tester)));

    await finger.up();
  });

  for (final end in TabEnd.values) {
    final tab = end.tab;
    final other = end.other.tab;

    for (final (fraction, settlesOn) in [(0.4, tab), (0.6, other)]) {
      testWidgets('AC-9: a pull on $tab reversed $fraction of a page past the '
          'end settles on $settlesOn', (tester) async {
        await pumpAtEnd(tester, end);
        final finger = await holdPull(tester, end);

        final back = 200 + fraction * pageWidth(tester);
        await dragDp(tester, finger, -end.outward * back);
        await finger.up();
        await tester.pumpAndSettle();

        expectAtRestOn(tester, settlesOn);
      });
    }

    testWidgets('AC-9: a pull on $tab flung back settles on $other without a '
        'jump', (tester) async {
      await pumpAtEnd(tester, end);
      final finger = await holdPull(tester, end);

      await _flingOn(tester, finger, -end.outward * 60, 1000);
      expect(pullAt(tester, end), isOffset(pullFor(140)));
      await tester.pumpAndSettle();

      expectAtRestOn(tester, other);
    });

    testWidgets('AC-10: one drag from $tab across a whole page pulls past '
        '$other', (tester) async {
      await pumpAtEnd(tester, end);
      final selected = selectedTab(tester);

      final finger = await tester.startGesture(tester.getCenter(swipePages));
      await dragDp(
        tester,
        finger,
        end.other.outward * (pageWidth(tester) + 80),
      );
      expect(pullAt(tester, end.other), isOffset(18.46));
      expect(pillRect(tester), cellRect(tester, other));
      expect(selectedTab(tester), selected);

      await finger.up();
      await tester.pumpAndSettle();
      expectAtRestOn(tester, other);
    });

    testWidgets('AC-11: a slide grabbed midway and dragged past $tab pulls', (
      tester,
    ) async {
      await pumpAtEnd(tester, TabEnd.movies);
      await slideFor(tester, 'Settings', ms(60));
      final finger = await tester.startGesture(tester.getCenter(swipePages));
      final toEnd = screenLeft(tester, tab).abs();
      expect(toEnd, greaterThan(0));

      await dragDp(tester, finger, end.outward * (toEnd + 50));
      expect(pullAt(tester, end), isOffset(pullFor(50)));
      expect(pillRect(tester), cellRect(tester, tab));

      await finger.up();
      await tester.pumpAndSettle();
      expectAtRestOn(tester, tab);
    });
  }
}
