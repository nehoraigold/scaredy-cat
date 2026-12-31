import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'dot_drag_harness.dart';
import 'ring_marks_harness.dart' show spoilerFreeOf;
import 'timer_ring_harness.dart';

/// Checks that the dot is plain, and that holding and turning it does nothing.
Future<void> _expectNoGrab(WidgetTester tester, AppHarness app) async {
  final before = app.clock.elapsed;
  app.tapFeedback.reset();
  expect(ringPainter(tester).geometry, RingGeometry.timer);

  final finger = await DotFinger.hold(tester);
  await finger.turn(-0.1);
  expectNotHeld(tester);
  await finger.release();

  expect(app.tapFeedback.tapCount, 0);
  expect(app.clock.elapsed, before);
}

void main() {
  testWidgets('#404 AC-20: a finished movie\'s dot is plain and can\'t be '
      'grabbed', (tester) async {
    final app = await startOnPhone(tester, minutes(100));

    await _expectNoGrab(tester, app);
  });

  testWidgets('#404 AC-20: with no runtime, spoiler-free on takes the knob '
      'away at once and off brings it back', (tester) async {
    final app = await startOnPhone(
      tester,
      minutes(25),
      movie: endlessMovie,
      spoilerFree: true,
    );
    await _expectNoGrab(tester, app);

    await spoilerFreeOf(tester).choose(value: false);
    await tester.pump();
    expect(ringPainter(tester).geometry, RingGeometry.timerWithKnob);
    final finger = await DotFinger.hold(tester);
    expect(isHeld(tester), isTrue);
    await finger.release();

    await spoilerFreeOf(tester).choose(value: true);
    await tester.pump();
    await _expectNoGrab(tester, app);
  });

  testWidgets('#404 AC-21: a movie that finishes under a pressing finger '
      'isn\'t grabbed', (tester) async {
    final app = await startOnPhone(tester, minutes(99, 59));
    final finger = await DotFinger.press(tester);
    await tester.pump(const Duration(milliseconds: 100));
    app.clock.tickAt(minutes(100));
    await tester.pump(AppMotion.dotHold);
    await tester.pumpAndSettle();

    expectNotHeld(tester);
    expect(app.tapFeedback.tapCount, 0);
    await finger.release();
  });

  testWidgets('#404 AC-22: with no runtime and no scares, a drag goes nowhere '
      'and throws nothing', (tester) async {
    final app = await startScareless(
      tester,
      movieWithScaresAt('Empty', []),
      minutes(5),
    );
    final finger = await DotFinger.hold(tester);
    await finger.turn(0.2);
    await finger.release();

    expect(tester.takeException(), isNull);
    expect(app.clock.elapsed, minutes(5));
  });
}
