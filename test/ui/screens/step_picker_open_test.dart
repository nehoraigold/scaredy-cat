import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../pressed_fill_probe.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

const _justShort = Duration(milliseconds: 1);

/// 0:00 is both its start and its end, so neither arrow can move.
final _nowhereToGo = movieWithScaresAt('Opening', [Duration.zero]);

void main() {
  for (final (name, arrow) in skipArrows) {
    for (final isPaused in [false, true]) {
      testWidgets('#403 AC-1: holding $name, paused $isPaused, opens its '
          'picker with one haptic and changes nothing', (tester) async {
        final app = await startSkippingAt(
          tester,
          seconds(90),
          isPaused: isPaused,
        );
        final before = timerState(tester, app);

        final finger = await tester.press(arrow);
        await tester.pump(kLongPressTimeout);
        await tester.pumpAndSettle();
        expectOpenOver(tester, arrow);
        expect(app.tapFeedback.tapCount, 1);

        await finger.up();
        await tester.pumpAndSettle();
        expectOpenOver(tester, arrow);
        expect(app.tapFeedback.tapCount, 1);
        expect(timerState(tester, app), before);
        expect(selectedStep(tester), 5);
        final tops = [
          for (final step in [30, 15, 5]) tester.getRect(stepOption(step)).top,
        ];
        expect(tops, [...tops]..sort());
      });
    }
  }

  testWidgets('#403 AC-2: a finger that lifts just before the long press taps, '
      'and one that slides off does nothing', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));

    final tap = await tester.press(skipForward);
    await tester.pump(kLongPressTimeout - _justShort);
    await tap.up();
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, seconds(95));
    expect(app.tapFeedback.tapCount, 1);
    expect(stepPicker, findsNothing);

    final slide = await tester.press(skipForward);
    await tester.pump(kLongPressTimeout - _justShort);
    await slide.moveBy(const Offset(0, -200));
    await tester.pump(kLongPressTimeout);
    await slide.up();
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, seconds(95));
    expect(app.tapFeedback.tapCount, 1);
    expect(stepPicker, findsNothing);
  });

  testWidgets('#403 AC-2: sliding onto an option and lifting there picks '
      'nothing', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final before = timerState(tester, app);
    final finger = await tester.press(skipBack);
    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();

    await finger.moveTo(tester.getCenter(stepOption(30)));
    await finger.up();
    await tester.pumpAndSettle();

    expect(selectedStep(tester), 5);
    expect(timerState(tester, app), before);
  });

  for (final (state, start, movie, arrows) in [
    ('back at 0:00', Duration.zero, withRuntime, [skipBack]),
    (
      'back at 0.6 s',
      const Duration(milliseconds: 600),
      withRuntime,
      [skipBack],
    ),
    ('forward at the last scare', seconds(120), noRuntime, [skipForward]),
    ('both arrows', Duration.zero, _nowhereToGo, [skipBack, skipForward]),
  ]) {
    testWidgets('#403 AC-3: $state, disabled, shows no press and ignores a tap '
        'but opens its picker when held', (tester) async {
      final app = await startSkippingAt(tester, start, movie: movie);
      final before = timerState(tester, app);

      for (final arrow in arrows) {
        app.tapFeedback.reset();
        expect(isSkipEnabled(tester, arrow), isFalse);
        final press = await tester.press(arrow);
        await _expectNoFill(tester, arrow, kLongPressTimeout - _justShort);
        await press.up();
        await tester.pumpAndSettle();
        expect(app.tapFeedback.tapCount, 0);
        expect(stepPicker, findsNothing);

        final hold = await tester.press(arrow);
        await _expectNoFill(tester, arrow, kLongPressTimeout);
        await hold.up();
        await tester.pumpAndSettle();
        expectOpenOver(tester, arrow);
        expect(app.tapFeedback.tapCount, 1);
        expect(timerState(tester, app), before);
        await tester.tap(stepOption(5));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('#403 AC-4: two fingers holding both arrows open one picker with '
      'one haptic', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));

    final fingers = [
      await tester.press(skipBack),
      await tester.press(skipForward),
    ];
    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    for (final finger in fingers) {
      await finger.up();
    }
    await tester.pumpAndSettle();

    expectOpenOver(tester, skipBack);
    expect(app.tapFeedback.tapCount, 1);
  });
}

/// Lets [time] pass and checks that [arrow] never looks pressed.
Future<void> _expectNoFill(
  WidgetTester tester,
  Finder arrow,
  Duration time,
) async {
  const frame = Duration(milliseconds: 25);
  for (var left = time; left > Duration.zero; left -= frame) {
    await tester.pump(left < frame ? left : frame);
    expect(paintedFillColor(tester, pressedFillIn(arrow)).a, 0);
  }
}
