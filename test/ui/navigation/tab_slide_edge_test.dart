import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_swipe_harness.dart';

/// Swipes from Movies and stops 60 ms into the settle on Settings.
Future<void> _startSwipeSettle(WidgetTester tester) async {
  await (await holdSwipe(tester, -0.6)).up();
  await tester.pump();
  await tester.pump(ms(60));
}

void main() {
  testWidgets('E-7: a tap on Movies turns a swipe settle around', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    await _startSwipeSettle(tester);

    await switchWithoutJump(tester, 'Movies');
    await tester.pump(AppMotion.move);

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('E-7: a tap on Settings does not restart a settle on it', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    await _startSwipeSettle(tester);

    await startSwitchTo(tester, 'Settings');
    await tester.pump(ms(65));
    expectSlidAt(tester, slidePosition(ms(125), from: 0.6));
    await tester.pump(ms(125));
    expectSlidAt(tester, 1);
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('E-8: rapid taps never make the pages jump', (tester) async {
    await pumpSwipeApp(tester);

    for (final tab in ['Settings', 'Movies', 'Settings', 'Movies']) {
      await switchWithoutJump(tester, tab);
      await tester.pump(ms(16));
    }
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Movies');

    await tester.tap(inBar(find.text('Settings')));
    await tester.tap(inBar(find.text('Movies')));
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('E-9: a tap at 249 ms turns around, and one at 250 ms starts a '
      'full slide', (tester) async {
    await pumpSwipeApp(tester);

    await slideFor(tester, 'Settings', ms(249));
    await switchWithoutJump(tester, 'Movies');
    await tester.pump(AppMotion.move);
    expectAtRestOn(tester, 'Movies');

    await slideFor(tester, 'Settings', ms(250));
    expect(await switchWithoutJump(tester, 'Movies'), 1);
    await tester.pump(ms(125));
    expectSlidAt(tester, slidePosition(ms(125), from: 1, to: 0));
    await tester.pump(ms(125));
    expectAtRestOn(tester, 'Movies');
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('E-10: a tap after $name turns on mid-slide cuts', (
      tester,
    ) async {
      await pumpSwipeApp(tester);
      await slideFor(tester, 'Settings', ms(60));

      useReduceMotionSetting(tester, setting);
      await tester.pump();
      await startSwitchTo(tester, 'Movies');

      expectAtRestOn(tester, 'Movies');
      expect(tester.takeException(), isNull);
    });

    testWidgets('E-10: with $name a tap during a drag cuts to its tab, and '
        'the lift changes nothing', (tester) async {
      useReduceMotionSetting(tester, setting);
      await pumpSwipeApp(tester);
      final finger = await holdSwipe(tester, -0.3);

      await startSwitchTo(tester, 'Settings');
      expectAtRestOn(tester, 'Settings');
      await finger.up();
      await tester.pumpAndSettle();

      expectAtRestOn(tester, 'Settings');
    });
  }

  testWidgets('E-13: unmounting mid-slide throws nothing', (tester) async {
    final app = await pumpSwipeApp(tester);
    await slideFor(tester, 'Settings', ms(60));

    await app.unmount(tester);
    await tester.pump(AppMotion.move);

    expect(tester.takeException(), isNull);
  });

  testWidgets('E-13: a movie tapped mid-slide opens, and Back shows Settings '
      'at rest', (tester) async {
    final app = await pumpSwipeApp(tester);
    await slideFor(tester, 'Settings', ms(20));

    await app.openMovie(tester, SampleMovies.haunting.title);
    expect(find.byType(MovieScreen), findsOneWidget);
    await app.systemBack(tester);

    expectAtRestOn(tester, 'Settings');
  });
}
