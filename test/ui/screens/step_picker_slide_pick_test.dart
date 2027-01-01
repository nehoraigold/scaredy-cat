import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import 'compact_timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

const _savedNames = {15: 'fifteenSeconds', 30: 'thirtySeconds'};

/// Each arrow with where its amount is saved, which way it moves the timer and
/// what screen readers call it.
final _arrows = [
  (skipBack, BackSkipPreference.key, -1, 'Back'),
  (skipForward, ForwardSkipPreference.key, 1, 'Forward'),
];

void main() {
  for (final (index, (arrow, key, sign, name)) in _arrows.indexed) {
    for (final isPaused in [false, true]) {
      for (final step in [15, 30]) {
        testWidgets('#526 AC-1: $name held, slid onto $step and released, '
            'paused $isPaused, changes only that arrow', (tester) async {
          final (app, store) = await startWatchingSaves(tester, key: key);
          if (isPaused) await tapPlaybackControl(tester);
          final announced = recordAnnouncements(tester);

          final finger = await holdOpen(tester, arrow);
          await finger.slideTo(tester, step);
          await finger.lift(tester);

          final numbers = ['5', '5']..[index] = '$step';
          expect(stepPicker, findsNothing);
          expect(timerState(tester, app), [seconds(90), !isPaused, numbers]);
          expect(store.calls, [_savedNames[step]]);
          expect(announced, ['$name button skips $step seconds']);

          await tester.tap(arrow);
          await tester.pumpAndSettle();
          expect(app.clock.elapsed, seconds(90 + sign * step));
        });
      }
    }

    for (final current in stepsInOrder) {
      testWidgets('#526 AC-3: letting go of $name on the current $current only '
          'closes the picker', (tester) async {
        final (app, store) = await startWatchingSaves(
          tester,
          key: key,
          current: current,
        );
        final before = timerState(tester, app);
        final announced = recordAnnouncements(tester);

        final finger = await holdOpen(tester, arrow);
        await finger.slideTo(tester, current);
        await finger.lift(tester);

        expect(stepPicker, findsNothing);
        expect(timerState(tester, app), before);
        expect(store.calls, isEmpty);
        expect(announced, isEmpty);
      });
    }
  }

  testWidgets('#526 AC-2: each arrow slides back to 5 on its own', (
    tester,
  ) async {
    await startWithSteps(tester, seconds(90), back: 15, forward: 30);

    for (final (arrow, numbers) in [
      (skipBack, ['5', '30']),
      (skipForward, ['5', '5']),
    ]) {
      final finger = await holdOpen(tester, arrow);
      await finger.slideTo(tester, 5);
      await finger.lift(tester);
      expect(skipNumbers(tester), numbers);
    }
  });

  for (final leavesBetween in [false, true]) {
    testWidgets('#526 AC-4: only the last option visited is picked, leaving '
        'the picker in between: $leavesBetween', (tester) async {
      final (app, store) = await startWatchingSaves(tester);
      final announced = recordAnnouncements(tester);
      final finger = await holdOpen(tester, skipBack);

      for (final step in [5, 30, 15]) {
        if (leavesBetween) {
          await finger.slideToPlace(tester, tester.getCenter(skipForward));
        }
        await finger.slideTo(tester, step);
      }
      await finger.lift(tester);

      expect(skipNumbers(tester), ['15', '5']);
      expect(store.calls, [_savedNames[15]]);
      expect(announced, ['Back button skips 15 seconds']);
      expect(app.clock.elapsed, seconds(90));
    });
  }

  for (final (state, start, movie, arrows) in disabledArrows) {
    testWidgets('#526 AC-5: $state, disabled, still picks by sliding', (
      tester,
    ) async {
      final app = await startSkippingAt(tester, start, movie: movie);

      for (final arrow in arrows) {
        expect(isSkipEnabled(tester, arrow), isFalse);
        final finger = await holdOpen(tester, arrow);
        await finger.slideTo(tester, 15);
        await finger.lift(tester);

        expect(stepPicker, findsNothing);
        expect(
          find.descendant(of: arrow, matching: find.text('15')),
          findsOneWidget,
        );
        expect(app.clock.elapsed, start);
      }
    });
  }

  for (final (screen, size) in [
    (const Size(320, 568), compactPicker),
    (const Size(390, 844), regularPicker),
  ]) {
    testWidgets('#526 AC-6: on $screen every option of each arrow can be '
        'picked by sliding', (tester) async {
      await startSkippingAt(tester, seconds(90));
      await showOn(tester, screen, textScale: 1);

      for (final (index, (_, arrow)) in skipArrows.indexed) {
        for (final step in stepsInOrder) {
          final finger = await holdOpen(tester, arrow);
          expect(tester.getSize(stepPicker), size);
          await finger.slideTo(tester, step);
          await finger.lift(tester);

          expect(stepPicker, findsNothing);
          expect(skipNumbers(tester)[index], '$step');
        }
      }
    });
  }

  testWidgets(
    '#526 AC-7: opening gives the only haptic, and sliding and picking are '
    'silent',
    (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final calls = PlatformCallRecorder.start(tester);

      final finger = await holdOpen(tester, skipBack);
      for (final step in stepsInOrder) {
        await finger.slideTo(tester, step);
      }
      await finger.slideTo(tester, 15);
      await finger.lift(tester);

      expect(skipNumbers(tester), ['15', '5']);
      expect(app.tapFeedback.tapCount, 1);
      expect(calls.sounds, 0);
      expect(calls.haptics, isEmpty);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('#526 AC-8: an amount that fails to save still applies and is '
      'announced', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    app.preferenceStore.failWrites = true;
    final announced = recordAnnouncements(tester);

    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 30);
    await finger.lift(tester);

    expect(tester.takeException(), isNull);
    expect(skipNumbers(tester), ['30', '5']);
    expect(announced, ['Back button skips 30 seconds']);
  });
}
