import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import 'dot_drag_harness.dart';
import 'end_movie_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

void main() {
  testWidgets('#403 AC-28: while the dot is held, holding an arrow opens '
      'nothing, and afterwards it works', (tester) async {
    final app = await startOnPhone(tester, seconds(90), movie: withRuntime);
    final dot = await DotFinger.hold(tester);
    expect(isHeld(tester), isTrue);
    app.tapFeedback.reset();

    await holdArrow(tester, skipBack);
    expect(stepPicker, findsNothing);
    expect(app.tapFeedback.tapCount, 0);
    expect(isHeld(tester), isTrue);

    await dot.release();
    await holdArrow(tester, skipBack);
    expect(stepPicker, findsOneWidget);
    expect(app.tapFeedback.tapCount, 1);
  });

  testWidgets('#403 AC-28: a finger on an arrow since before the grab opens '
      'nothing', (tester) async {
    final app = await startOnPhone(tester, seconds(90), movie: withRuntime);
    final arrow = await tester.press(skipBack);
    await tester.pump(kPressTimeout);
    final dot = await DotFinger.hold(tester);
    app.tapFeedback.reset();

    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    expect(stepPicker, findsNothing);
    expect(app.tapFeedback.tapCount, 0);

    await arrow.up();
    await dot.release();
  });

  testWidgets('#403 AC-28: a grab closes the picker that opened while the '
      'finger waited on the dot', (tester) async {
    await startOnPhone(tester, seconds(90), movie: withRuntime);
    final arrow = await tester.press(skipBack);
    await tester.pump(kLongPressTimeout - AppMotion.dotHold ~/ 2);
    final dot = await DotFinger.press(tester);
    await tester.pump(AppMotion.dotHold ~/ 2);
    expect(stepPicker, findsOneWidget);

    await tester.pump(AppMotion.dotHold ~/ 2);
    await tester.pumpAndSettle();
    expect(isHeld(tester), isTrue);
    expect(stepPicker, findsNothing);

    await arrow.up();
    await dot.release();
  });

  testWidgets('#403 AC-29: with a picker open, a press and drag on the dot '
      'only closes it', (tester) async {
    final app = await startOnPhone(tester, seconds(90), movie: withRuntime);
    final before = timerState(tester, app);
    await holdArrow(tester, skipForward);

    final dot = await DotFinger.hold(tester);
    expect(isHeld(tester), isFalse);
    await dot.turn(0.1);
    await dot.release();

    expect(stepPicker, findsNothing);
    expect(timerState(tester, app), before);
  });

  for (final (state, second, arrow) in [
    ('an enabled', 40, skipForward),
    ('a disabled', 0, skipBack),
  ]) {
    testWidgets('#403 AC-30: with the menu open, holding $state arrow only '
        'closes it, and the next hold opens the picker', (tester) async {
      final app = await startSkippingAt(tester, seconds(second));
      await openEndMenu(tester);

      await holdArrow(tester, arrow);
      expect(isMenuOpen(tester), isFalse);
      expect(stepPicker, findsNothing);
      expect(app.tapFeedback.tapCount, 0);

      await holdArrow(tester, arrow);
      expect(stepPicker, findsOneWidget);
      expect(app.tapFeedback.tapCount, 1);
    });
  }
}
