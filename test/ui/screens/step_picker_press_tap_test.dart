import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_press_harness.dart';
import 'step_picker_slide_harness.dart';

/// Presses an option of the open picker with [button] of a mouse.
Future<TestGesture> _click(WidgetTester tester, int seconds, int button) async {
  final mouse = await tester.startGesture(
    tester.getCenter(stepOption(seconds)),
    kind: PointerDeviceKind.mouse,
    buttons: button,
  );
  await tester.pumpAndSettle();
  return mouse;
}

void main() {
  testWidgets('#533 AC-12: a quick tap picks its option once', (tester) async {
    final (app, store) = await startWatchingSaves(tester);
    await openPicker(tester, app, skipBack);
    final announced = recordAnnouncements(tester);

    await tester.tap(stepOption(30));
    await tester.pumpAndSettle();

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
    expect(store.calls, [savedStepNames[30]]);
    expect(announced, ['Back button skips 30 seconds']);
  });

  testWidgets('#533 AC-13: a quick tap shows its option growing, also while '
      'the picker fades out', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);
    final isGrowing = inExclusiveRange(1, AppTimerLayout.skipOptionGrowth);

    final finger = await tester.press(stepOption(15));
    await tester.pump();
    await tester.pump(AppMotion.quick ~/ 4);
    final beforeLift = drawnScale(tester, 15);
    expect(beforeLift, isGrowing);

    await finger.up();
    await tester.pump();
    await tester.pump(AppMotion.quick ~/ 4);
    expect(drawnScale(tester, 15), allOf(isGrowing, greaterThan(beforeLift)));

    await tester.pumpAndSettle();
    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['15', '5']);
  });

  for (final (name, pick) in <(String, Future<void> Function(WidgetTester))>[
    ('tapping', (tester) => tester.tap(stepOption(15))),
    (
      'sliding from 30 to',
      (tester) async {
        final finger = await pressOption(tester, 30);
        await finger.slideTo(tester, 15);
        await finger.lift(tester);
      },
    ),
  ]) {
    testWidgets('#533 AC-14: $name the current 15 only closes the picker', (
      tester,
    ) async {
      final (app, store) = await startWatchingSaves(tester, current: 15);
      final before = timerState(tester, app);
      await openPicker(tester, app, skipBack);
      final announced = recordAnnouncements(tester);

      await pick(tester);
      await tester.pumpAndSettle();

      expect(stepPicker, findsNothing);
      expect(timerState(tester, app), before);
      expect(store.calls, isEmpty);
      expect(announced, isEmpty);
      expect(app.tapFeedback.tapCount, 0);
    });
  }

  testWidgets('#533 AC-15: of two taps in one frame, only the first picks', (
    tester,
  ) async {
    final (app, store) = await startWatchingSaves(tester);
    await openPicker(tester, app, skipBack);
    final announced = recordAnnouncements(tester);

    await tester.tap(stepOption(15));
    await tester.tap(stepOption(30));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(skipNumbers(tester), ['15', '5']);
    expect(store.calls, [savedStepNames[15]]);
    expect(announced, ['Back button skips 15 seconds']);
  });

  testWidgets(
    '#533 AC-28: the secondary mouse button marks and picks nothing',
    (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      await openPicker(tester, app, skipBack);
      final expectNothingPicked = watchForPicks(tester, app);

      final mouse = await _click(tester, 15, kSecondaryButton);
      expectMarkedLook(tester, null);
      await mouse.lift(tester);

      expectNothingPicked();
      expectOpenOver(tester, skipBack);
    },
  );

  testWidgets('#533 AC-28: dragging with the primary mouse button marks and '
      'picks', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);

    final mouse = await _click(tester, 15, kPrimaryButton);
    expectMarked(tester, 15);
    await mouse.slideTo(tester, 30);
    expectMarked(tester, 30);
    await mouse.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
  });
}
