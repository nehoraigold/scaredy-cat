import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/watched_key_preference_store.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

/// The timer over a store that records what's saved for the back arrow.
Future<(AppHarness, WatchedKeyPreferenceStore)> _startWatchingSaves(
  WidgetTester tester,
) async {
  final store = WatchedKeyPreferenceStore(BackSkipPreference.key);
  final app = AppHarness([withRuntime], preferenceStore: store);
  await app.pump(tester);
  await app.openMovie(tester, withRuntime.title);
  await watchMovie(tester);
  await tickTo(tester, app, seconds(90));
  app.tapFeedback.reset();
  return (app, store);
}

void main() {
  for (final (index, (name, arrow)) in skipArrows.indexed) {
    for (final isPaused in [false, true]) {
      for (final step in [15, 30]) {
        testWidgets('#403 AC-5: picking $step for $name, paused $isPaused, '
            'changes only that arrow, silently', (tester) async {
          final app = await startSkippingAt(
            tester,
            seconds(90),
            isPaused: isPaused,
          );
          await holdArrow(tester, arrow);
          app.tapFeedback.reset();

          await tester.tap(stepOption(step));
          await tester.pumpAndSettle();

          final numbers = ['5', '5']..[index] = '$step';
          expect(stepPicker, findsNothing);
          expect(timerState(tester, app), [seconds(90), !isPaused, numbers]);
          expect(app.tapFeedback.tapCount, 0);

          await pickStep(tester, arrow, 5);
          expect(skipNumbers(tester), ['5', '5']);
        });
      }
    }
  }

  for (final isPaused in [false, true]) {
    testWidgets('#403 AC-6: each arrow moves by its own number, paused '
        '$isPaused', (tester) async {
      final app = await startWithSteps(
        tester,
        seconds(100),
        back: 30,
        forward: 15,
      );
      if (isPaused) await tapPlaybackControl(tester);
      app.tapFeedback.reset();
      final announced = recordAnnouncements(tester);

      await tester.tap(skipBack);
      await tester.pump();
      expect(app.clock.elapsed, seconds(70));
      await tester.tap(skipForward);
      await tester.pump();
      expect(app.clock.elapsed, seconds(85));

      expect(announced, ['Moved to 0:01:10', 'Moved to 0:01:25']);
      expect(app.tapFeedback.tapCount, 2);
      expect(app.clock.isRunning, !isPaused);
    });
  }

  testWidgets('#403 AC-6: a tap in the frame after a pick moves by the new '
      'number', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);

    await tester.tap(stepOption(15));
    await tester.pump();
    await tester.tap(skipBack);

    expect(app.clock.elapsed, seconds(75));
    await tester.pumpAndSettle();
  });

  testWidgets('#403 AC-7: back 30 stops at 0:00:00 and turns off', (
    tester,
  ) async {
    final app = await startWithSteps(tester, seconds(20), back: 30);
    final announced = recordAnnouncements(tester);

    await tester.tap(skipBack);
    await tester.pumpAndSettle();

    expect(app.clock.elapsed, Duration.zero);
    expect(announced, ['Moved to 0:00:00']);
    expect(skipStates(tester), [false, true]);
  });

  testWidgets('#403 AC-7: forward 30 past the runtime finishes there', (
    tester,
  ) async {
    final app = await startWithSteps(tester, seconds(160), forward: 30);
    final announced = recordAnnouncements(tester);

    await tester.tap(skipForward);
    await tester.pumpAndSettle();

    expect(app.clock.elapsed, seconds(180));
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expect(announced.first, 'Moved to 0:03:00');
  });

  testWidgets('#403 AC-7: with no runtime, forward 30 stops at the last scare '
      'with no warning or finish, and turns off', (tester) async {
    final app = await startWithSteps(
      tester,
      seconds(100),
      forward: 30,
      movie: noRuntime,
    );
    final before = warnings(app);
    final announced = recordAnnouncements(tester);

    await tester.tap(skipForward);
    await tester.pumpAndSettle();

    expect(app.clock.elapsed, seconds(120));
    expect(warnings(app), before);
    expect(find.text(PlaybackPhaseLabel.finished), findsNothing);
    expect(announced, ['Moved to 0:02:00']);
    expect(skipStates(tester), [true, false]);
  });

  testWidgets('#403 AC-10: the current number only closes the picker', (
    tester,
  ) async {
    final (app, store) = await _startWatchingSaves(tester);
    final before = timerState(tester, app);
    await holdArrow(tester, skipBack);
    app.tapFeedback.reset();
    final announced = recordAnnouncements(tester);

    await tester.tap(stepOption(5));
    await tester.pumpAndSettle();

    expect(stepPicker, findsNothing);
    expect(timerState(tester, app), before);
    expect(app.tapFeedback.tapCount, 0);
    expect(announced, isEmpty);
    expect(store.calls, isEmpty);
  });

  testWidgets(
    '#403 AC-11: a double tap on an option saves and announces once',
    (tester) async {
      final (app, store) = await _startWatchingSaves(tester);
      await holdArrow(tester, skipBack);
      final announced = recordAnnouncements(tester);
      final option = tester.getCenter(stepOption(30));

      await tester.tapAt(option);
      await tester.tapAt(option);
      await tester.pump();
      await tester.tapAt(option);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(store.calls, ['thirtySeconds']);
      expect(announced, ['Back button skips 30 seconds']);
      expect(app.clock.elapsed, seconds(90));
      expect(skipNumbers(tester), ['30', '5']);
    },
  );

  testWidgets("#403 AC-11: a tap on the picker's padding leaves it open", (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(90));
    final before = timerState(tester, app);
    await holdArrow(tester, skipBack);

    await tester.tapAt(
      tester.getRect(stepPicker).centerLeft +
          const Offset(AppSpacing.xs / 2, 0),
    );
    await tester.pumpAndSettle();

    expect(stepPicker, findsOneWidget);
    expect(timerState(tester, app), before);
  });
}
