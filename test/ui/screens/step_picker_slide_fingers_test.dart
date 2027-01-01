import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

const _justShort = Duration(milliseconds: 1);

void main() {
  for (final (name, useSecondFinger) in [
    (
      'taps outside the picker',
      (WidgetTester tester) =>
          tester.tap(find.byType(ElapsedLine), warnIfMissed: false),
    ),
    (
      'holds the other arrow',
      (WidgetTester tester) => holdArrow(tester, skipForward),
    ),
  ]) {
    testWidgets('#526 AC-23: once a second finger $name, the first picks '
        'nothing', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final expectNothingPicked = watchForPicks(tester, app);
      final finger = await holdOpen(tester, skipBack);
      final option = tester.getCenter(stepOption(15));

      await useSecondFinger(tester);
      await tester.pumpAndSettle();
      await finger.slideToPlace(tester, option);
      await finger.lift(tester);

      expect(stepPicker, findsNothing);
      expectNothingPicked();
    });
  }

  testWidgets('#526 AC-23: once a second finger taps 30, only that tap picks', (
    tester,
  ) async {
    final (app, store) = await startWatchingSaves(tester);
    final announced = recordAnnouncements(tester);
    final finger = await holdOpen(tester, skipBack);
    final option = tester.getCenter(stepOption(15));

    await tester.tap(stepOption(30));
    await tester.pumpAndSettle();
    await finger.slideToPlace(tester, option);
    await finger.lift(tester);

    expect(store.calls, ['thirtySeconds']);
    expect(announced, ['Back button skips 30 seconds']);
    expect(timerState(tester, app), [
      seconds(90),
      true,
      ['30', '5'],
    ]);
  });

  testWidgets("#526 AC-24: a finger whose picker closed can't pick in the "
      "next finger's", (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    final finger = await holdOpen(tester, skipBack);
    await app.systemBack(tester);
    await holdArrow(tester, skipForward);

    await finger.slideTo(tester, 15);
    expectMarked(tester, null);
    await finger.lift(tester);

    expectNothingPicked();
    expectOpenOver(tester, skipForward);
  });

  testWidgets("#526 AC-25: of two fingers, the one that didn't open the picker "
      "can't pick", (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    await tester.press(skipBack);
    final late = await tester.press(skipForward);
    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    expectOpenOver(tester, skipBack);

    await late.slideTo(tester, 15);
    expectMarked(tester, null);
    await late.lift(tester);

    expectNothingPicked();
    expectOpenOver(tester, skipBack);
  });

  testWidgets('#526 AC-27: a finger that drifted onto an option before the '
      'picker opened marks nothing until it moves', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    final top = tester.getRect(skipBack).topCenter;
    final finger = await tester.startGesture(top + const Offset(0, 2));
    final drifted = top - const Offset(0, kTouchSlop - 4);

    await finger.moveTo(drifted);
    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    expect(tester.getRect(stepOption(5)).contains(drifted), isTrue);
    expectMarked(tester, null);
    await finger.lift(tester);

    expectNothingPicked();
    expectOpenOver(tester, skipBack);
  });

  for (final (name, position) in [
    ('enabled', seconds(90)),
    ('disabled', Duration.zero),
  ]) {
    testWidgets('#526 AC-28: sliding off an $name arrow before the long press '
        'opens and picks nothing', (tester) async {
      final app = await startSkippingAt(tester, position);
      final expectNothingPicked = watchForPicks(tester, app);
      final probe = await holdOpen(tester, skipBack);
      final option = tester.getCenter(stepOption(15));
      await probe.lift(tester);
      await app.systemBack(tester);
      expect(isSkipEnabled(tester, skipBack), name == 'enabled');

      final finger = await tester.press(skipBack);
      await tester.pump(kLongPressTimeout - _justShort);
      await finger.moveTo(option);
      await tester.pump(kLongPressTimeout);
      await finger.lift(tester);

      expect(stepPicker, findsNothing);
      expectNothingPicked();
    });
  }
}
