import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import 'dot_drag_harness.dart';
import 'movie_timer_harness.dart';
import 'timer_ring_harness.dart';

const _sides = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];

/// The center of the grab circle: the dot's, moved down when the dial's top
/// edge would cut it.
Offset _targetCenter(WidgetTester tester) {
  final dot = dotCenter(tester);
  final top = tester.getTopLeft(find.byType(MovieTimerDial)).dy + halfTarget;
  return dot.dy < top ? Offset(dot.dx, top) : dot;
}

Future<bool> _grabsAt(WidgetTester tester, Offset point) async {
  final gesture = await tester.startGesture(point);
  await tester.pump(AppMotion.dotHold);
  final grabs = isHeld(tester);
  await gesture.cancel();
  await tester.pumpAndSettle();
  return grabs;
}

void _expectUntouched(WidgetTester tester, AppHarness app) {
  expectNotHeld(tester);
  expect(app.tapFeedback.tapCount, 0);
  expect(app.clock.elapsed, minutes(25));
}

void main() {
  for (final isPaused in [false, true]) {
    for (final isMotionReduced in [false, true]) {
      testWidgets('#404 AC-1: 199 ms does nothing and 200 ms grabs, paused '
          '$isPaused, reduce motion $isMotionReduced', (tester) async {
        final app = await startOnPhone(tester, minutes(25), isPaused: isPaused);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: isMotionReduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpAndSettle();

        final short = await DotFinger.press(tester);
        await tester.pump(AppMotion.dotHold - const Duration(milliseconds: 1));
        await short.release();
        _expectUntouched(tester, app);

        final long = await DotFinger.hold(tester);
        expectHeld(tester, ['Elapsed', '0:25:00', 'Next scare in 05:00']);
        expect(app.tapFeedback.tapCount, 1);
        await long.release();
      });
    }
  }

  testWidgets('#404 AC-2: a tap, a double tap or a swipe across the dot does '
      'nothing', (tester) async {
    final app = await startOnPhone(tester, minutes(25));

    await tester.tapAt(dotCenter(tester));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(dotCenter(tester));
    await tester.pumpAndSettle();
    _expectUntouched(tester, app);

    final swipe = await DotFinger.press(tester, offset: const Offset(0, -30));
    for (var move = 0; move < 4; move++) {
      await tester.pump(const Duration(milliseconds: 20));
      await swipe.gesture.moveBy(const Offset(0, 15));
    }
    await tester.pump(AppMotion.dotHold);
    _expectUntouched(tester, app);
    await swipe.release();
    _expectUntouched(tester, app);
  });

  testWidgets(
    '#404 AC-2: straying 12 dp before 200 ms gives up, 5 dp still grabs '
    'without moving the time',
    (tester) async {
      final app = await startOnPhone(tester, minutes(25));

      for (final stray in [const Offset(0, 12), const Offset(-12, 0)]) {
        final strayed = await DotFinger.press(tester);
        await tester.pump(const Duration(milliseconds: 100));
        await strayed.gesture.moveBy(stray);
        await tester.pump(AppMotion.dotHold);
        _expectUntouched(tester, app);
        await strayed.release();
      }

      final trembling = await DotFinger.press(tester);
      await tester.pump(const Duration(milliseconds: 100));
      await trembling.gesture.moveBy(const Offset(0, 5));
      await tester.pump(AppMotion.dotHold);
      await tester.pumpAndSettle();
      expectHeld(tester, ['Elapsed', '0:25:00', 'Next scare in 05:00']);
      await trembling.release();
      expect(app.clock.elapsed, minutes(25));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('#404 AC-2: a hold on the ring away from the dot does nothing', (
    tester,
  ) async {
    final app = await startOnPhone(tester, minutes(25));

    for (final point in [
      pointOnRing(tester, 0),
      pointOnRing(tester, 0.5),
      pointOnRing(tester, 0.75),
      tester.getCenter(find.byType(MovieTimerDial)),
    ]) {
      expect(await _grabsAt(tester, point), isFalse, reason: '$point');
    }
    _expectUntouched(tester, app);
  });

  testWidgets('#404 AC-3: the grab circle is 64 dp across at every hour, also '
      'outside the ring\'s box', (tester) async {
    final app = await startOnPhone(tester, Duration.zero);

    for (final minute in [0, 25, 50, 75]) {
      await tickTo(tester, app, minutes(minute));
      final target = _targetCenter(tester);
      for (final side in _sides) {
        final reason = '$minute min, $side';
        expect(
          await _grabsAt(tester, target + side * 30),
          isTrue,
          reason: reason,
        );
        expect(
          await _grabsAt(tester, target + side * 36),
          isFalse,
          reason: reason,
        );
      }
    }
  });

  for (final size in const [Size(320, 480), Size(360, 568)]) {
    testWidgets('#404 AC-3: at $size the circle at 12 o\'clock moves down to '
        'stay whole', (tester) async {
      await startOnPhone(tester, Duration.zero, size: size);
      final target = _targetCenter(tester);
      expect(target.dy, greaterThan(dotCenter(tester).dy));

      expect(await _grabsAt(tester, dotCenter(tester)), isTrue);
      for (final side in _sides) {
        expect(
          await _grabsAt(tester, target + side * 31),
          isTrue,
          reason: '$side',
        );
      }
    });
  }

  testWidgets('#404 AC-4: the time follows the finger\'s angle only, from '
      'wherever it pressed', (tester) async {
    await startOnPhone(tester, minutes(25));
    final finger = await DotFinger.hold(tester, offset: const Offset(-25, 0));
    final before = ringPainter(tester).progress;
    expectHeld(tester, ['Elapsed', '0:25:00', 'Next scare in 05:00']);
    expect(before, 0.25);

    await finger.goTo(distance: 40);
    await finger.goTo(distance: 170);
    expect(ringPainter(tester).progress, before);

    await finger.goTo(distance: 124);
    await finger.turn(0.25);
    expectHeld(tester, ['Elapsed', '0:50:00', 'No more warnings']);
    await finger.release();
  });

  testWidgets('#404 AC-5: on a dial that is scrolled down, a hold drags '
      'without scrolling and a quick swipe scrolls', (tester) async {
    final app = await startOnPhone(tester, minutes(49));
    useSurface(tester, const Size(320, 480));
    await tester.pumpAndSettle();
    final scroll = topBlockPosition(tester);
    scroll.jumpTo(scroll.maxScrollExtent / 2);
    await tester.pumpAndSettle();
    final offset = scroll.pixels;
    expect(offset, greaterThan(0));

    final finger = await DotFinger.hold(tester);
    expect(isHeld(tester), isTrue);
    await finger.gesture.moveBy(const Offset(0, -60));
    await finger.gesture.moveBy(const Offset(0, 30));
    await tester.pumpAndSettle();
    expect(scroll.pixels, offset);
    await finger.cancel();

    await tester.timedDragFrom(
      dotCenter(tester),
      const Offset(0, 50),
      const Duration(milliseconds: 80),
    );
    await tester.pumpAndSettle();
    expect(scroll.pixels, lessThan(offset));
    expectNotHeld(tester);
    expect(app.clock.elapsed, minutes(49));
  });
}
