import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'compact_timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_press_harness.dart';
import 'step_picker_slide_harness.dart';

const _smallPhone = Size(320, 568);

/// Where letting go picks nothing.
final _offTheOptions = <String, Offset Function(WidgetTester)>{
  'the arrow': (tester) => tester.getCenter(skipBack),
  "the capsule's padding": capsulePadding,
  'just beside the capsule': besideCapsule,
  'play/pause': (tester) => tester.getCenter(find.byType(PlaybackControl)),
  'the other arrow': (tester) => tester.getCenter(skipForward),
};

/// Presses 15 in the open back picker and lets go at [place], which must do
/// nothing.
Future<void> _expectLettingGoDoesNothing(
  WidgetTester tester,
  AppHarness app,
  Offset place,
) async {
  final expectNothingPicked = watchForPicks(tester, app);
  final finger = await pressOption(tester, 15);
  expectMarkedLook(tester, 15);

  await finger.slideToPlace(tester, place);
  expectMarkedLook(tester, null);
  await finger.lift(tester);

  expectNothingPicked();
  expectMarkedLook(tester, null);
  expectOpenOver(tester, skipBack);
  expect(app.tapFeedback.tapCount, 0);
}

void main() {
  for (final (id, screen, size) in [
    ('AC-5', const Size(390, 844), regularPicker),
    ('AC-11', _smallPhone, compactPicker),
  ]) {
    for (final (index, (arrow, key, _, name)) in savedArrows.indexed) {
      testWidgets('#533 $id: on $screen the mark in the $name picker follows '
          'the pressing finger, and letting go picks it', (tester) async {
        final (app, store) = await startWatchingSaves(tester, key: key);
        await showOn(tester, screen, textScale: 1);
        await openPicker(tester, app, arrow);
        expect(tester.getSize(stepPicker), size);
        final announced = recordAnnouncements(tester);

        final finger = await pressOption(tester, 15);
        expectMarkedLook(tester, 15);
        for (final step in [30, 5, 30]) {
          await finger.slideTo(tester, step);
          expectMarkedLook(tester, step);
        }
        await finger.lift(tester);

        expect(stepPicker, findsNothing);
        final numbers = ['5', '5']..[index] = '30';
        expect(timerState(tester, app), [seconds(90), true, numbers]);
        expect(store.calls, [savedStepNames[30]]);
        expect(announced, ['$name button skips 30 seconds']);
        expect(app.tapFeedback.tapCount, 0);
      });
    }
  }

  testWidgets('#533 AC-6: a slide shorter than the touch slop picks the option '
      'it ends on', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);
    final line = tester.getRect(stepOption(15)).topCenter;
    const step = Offset(0, 2);
    expect((step * 2).distance, lessThan(kTouchSlop));

    final finger = await tester.startGesture(line + step);
    await tester.pumpAndSettle();
    expectMarkedLook(tester, 15);
    await finger.slideToPlace(tester, line - step);
    expectMarkedLook(tester, 30);
    await finger.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
  });

  for (final MapEntry(key: name, value: place) in _offTheOptions.entries) {
    testWidgets('#533 AC-7: sliding off a pressed 15 and letting go on $name '
        'does nothing', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      await openPicker(tester, app, skipBack);

      await _expectLettingGoDoesNothing(tester, app, place(tester));
    });
  }

  testWidgets('#533 AC-11: on a small phone, letting go just beside the '
      'compact capsule does nothing', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    await showOn(tester, _smallPhone, textScale: 1);
    await openPicker(tester, app, skipBack);
    expect(tester.getSize(stepPicker), compactPicker);

    await _expectLettingGoDoesNothing(tester, app, besideCapsule(tester));
  });

  testWidgets('#533 AC-8: a pressing finger that left the picker can slide '
      'back and pick', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);
    final finger = await pressOption(tester, 15);
    await finger.slideToPlace(tester, tester.getCenter(skipForward));
    expectMarked(tester, null);

    await finger.slideTo(tester, 30);
    expectMarkedLook(tester, 30);
    await finger.lift(tester);

    expect(skipNumbers(tester), ['30', '5']);
  });

  testWidgets('#533 AC-9: after letting go elsewhere, a new press marks and '
      'picks', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);
    final first = await pressOption(tester, 15);
    await first.slideToPlace(tester, tester.getCenter(skipForward));
    await first.lift(tester);

    final second = await pressOption(tester, 30);
    expectMarkedLook(tester, 30);
    await second.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
  });

  testWidgets("#533 AC-10: a press that starts on the capsule's padding marks "
      'and picks nothing', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    await openPicker(tester, app, skipBack);
    final expectNothingPicked = watchForPicks(tester, app);

    final finger = await tester.startGesture(capsulePadding(tester));
    await finger.slideTo(tester, 15);
    expectMarkedLook(tester, null);
    await finger.lift(tester);

    expectNothingPicked();
    expectOpenOver(tester, skipBack);
  });
}
