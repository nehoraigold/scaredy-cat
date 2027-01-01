import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_press_harness.dart';
import 'step_picker_slide_harness.dart';

void main() {
  for (final (name, arrow) in skipArrows) {
    for (final step in stepsInOrder) {
      testWidgets('#533 AC-1: pressing $step in the $name picker marks it at '
          'once', (tester) async {
        final app = await startSkippingAt(tester, seconds(90));
        await openPicker(tester, app, arrow);
        final start = tester.binding.clock.now();

        final finger = await tester.press(stepOption(step));
        await tester.pump();
        await tester.pump(AppMotion.quick ~/ 2);
        expect(
          drawnScale(tester, step),
          inExclusiveRange(1, AppTimerLayout.skipOptionGrowth),
        );
        await tester.pump(AppMotion.quick ~/ 2);

        expectMarkedLook(tester, step);
        expect(
          tester.binding.clock.now().difference(start),
          lessThan(kLongPressTimeout),
        );
        await finger.lift(tester);
      });
    }
  }

  testWidgets('#533 AC-2: a resting finger keeps its option marked, and picks '
      'only when it lifts', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    await openPicker(tester, app, skipBack);
    final expectNothingPicked = watchForPicks(tester, app);

    final finger = await pressOption(tester, 15);
    await tester.pump(kLongPressTimeout * 2);
    await tester.pumpAndSettle();

    expectMarkedLook(tester, 15);
    expectOpenOver(tester, skipBack);
    expect(app.tapFeedback.tapCount, 0);
    expectNothingPicked();
    await finger.lift(tester);
    expect(skipNumbers(tester), ['15', '5']);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#533 AC-3: with $name a pressed option is full size in one '
        'frame', (tester) async {
      useReduceMotionSetting(tester, setting);
      final app = await startSkippingAt(tester, seconds(90));
      await openPicker(tester, app, skipBack);

      final finger = await tester.press(stepOption(15));
      await tester.pump();

      expectMarked(tester, 15);
      await finger.lift(tester);
    });
  }

  testWidgets('#533 AC-4: an option pressed while the picker animates in is '
      'marked and picked', (tester) async {
    await startSkippingAt(tester, seconds(90));
    final opening = await tester.press(skipBack);
    await tester.pump(kLongPressTimeout);
    await opening.up();
    await tester.pump(AppMotion.quick ~/ 2);
    expect(tester.hasRunningAnimations, isTrue);

    final finger = await pressOption(tester, 15);
    expectMarkedLook(tester, 15);
    await finger.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['15', '5']);
  });

  testWidgets('#533 AC-27: screen readers hear the same picker while an option '
      'is pressed, and can still pick', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startSkippingAt(tester, seconds(90));
    await openPicker(tester, app, skipBack);
    String heard() => tester.getSemantics(stepPicker).toStringDeep();
    final before = heard();

    final finger = await pressOption(tester, 15);
    expectMarked(tester, 15);
    expect(heard(), before);

    await activate(
      tester,
      find.semantics.byLabel('30 seconds'),
      SemanticsAction.tap,
    );
    await finger.lift(tester);
    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
    semantics.dispose();
  });
}
