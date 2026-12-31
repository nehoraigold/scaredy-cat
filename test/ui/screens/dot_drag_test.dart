import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../timer_harness.dart';
import 'dot_drag_harness.dart';
import 'end_movie_harness.dart' show backToMovies;
import 'timer_ring_harness.dart';

void main() {
  for (final isPaused in [false, true]) {
    final state = isPaused ? 'paused' : 'playing';
    final status = isPaused ? PlaybackStatus.paused : PlaybackStatus.playing;

    testWidgets('#404 AC-6: $state, the readout, dot and arc follow the finger '
        'both ways, in whole seconds', (tester) async {
      await startOnPhone(tester, minutes(25), isPaused: isPaused);
      final finger = await DotFinger.hold(tester);

      for (final (turns, progress, elapsed) in [
        (0.25, 0.5, '0:50:00'),
        (-0.5, 0.0, '0:00:00'),
        // 11 of the 6000 seconds.
        (11 / 6000, 11 / 6000, '0:00:11'),
      ]) {
        await finger.turn(turns);
        expect(ringPainter(tester).progress, closeTo(progress, 1e-9));
        expect(textsIn(heldReadout)[1], elapsed);
      }
      await finger.release();
    });

    testWidgets('#404 AC-7: $state, a release sets the time there and changes '
        'nothing else', (tester) async {
      final app = await startOnPhone(tester, minutes(25), isPaused: isPaused);
      final finger = await DotFinger.hold(tester);
      await finger.turn(0.15);
      await finger.release();

      expectNotHeld(tester);
      expect(app.clock.elapsed, minutes(40));
      expect(timerPlayback(tester).status, status);
      expect(find.text('Elapsed 0:40:00'), findsOneWidget);
      expect(app.tapFeedback.tapCount, 1, reason: 'only the grab');
    });

    testWidgets('#404 AC-7: $state, a release without a move leaves the time '
        'alone', (tester) async {
      final app = await startOnPhone(tester, minutes(25), isPaused: isPaused);
      final finger = await DotFinger.hold(tester);
      await tickTo(tester, app, minutes(25, 7));
      await finger.release();

      expect(app.clock.elapsed, isPaused ? minutes(25) : minutes(25, 7));
      expect(timerPlayback(tester).status, status);
    });

    testWidgets('#404 AC-9: $state, a drag to the end finishes only on '
        'release', (tester) async {
      final app = await startOnPhone(tester, minutes(90), isPaused: isPaused);
      final finger = await DotFinger.hold(tester);
      await finger.turn(0.2);
      expectHeld(tester, ['Release to finish', '1:40:00']);
      expect(timerPlayback(tester).status, status);

      await finger.release();
      expect(timerPlayback(tester).status, PlaybackStatus.finished);
      expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
      expect(backToMovies, findsOneWidget);
      expect(app.alert.warned, isEmpty);
    });

    testWidgets('#404 AC-12: $state, a release at the start keeps going from '
        'there', (tester) async {
      final app = await startOnPhone(tester, minutes(5), isPaused: isPaused);
      final finger = await DotFinger.hold(tester);
      await finger.turn(-0.1);
      await finger.release();

      expect(app.clock.elapsed, Duration.zero);
      expect(timerPlayback(tester).status, status);
      final buttons = tester.widgetList<AdjustTimeButton>(
        find.byType(AdjustTimeButton),
      );
      expect(
        [for (final button in buttons) button.onPressed != null],
        [false, false, true, true],
      );
      if (isPaused) await tapPlaybackControl(tester);
      await tickTo(tester, app, minutes(9, 57));
      expect(warnedTimes(app), [minutes(10)]);
    });
  }

  for (final (stop, from, into, elapsed) in [
    ('start', minutes(5), -1, '0:00:00'),
    ('end', minutes(95), 1, '1:40:00'),
  ]) {
    testWidgets('#404 AC-8: the dot waits at the $stop however far the finger '
        'goes, and gives one tap per arrival', (tester) async {
      final app = await startOnPhone(tester, from);
      final finger = await DotFinger.hold(tester);
      app.tapFeedback.reset();

      await finger.turn(into * 0.1);
      expect(textsIn(heldReadout)[1], elapsed);
      expect(app.tapFeedback.tapCount, 1);
      await finger.turn(into * 1.3);
      expect(textsIn(heldReadout)[1], elapsed);
      await finger.turn(-into * 1.34);
      expect(textsIn(heldReadout)[1], elapsed, reason: '0.01 past the stop');
      expect(dotCenter(tester).dx, closeTo(180, 0.01));
      expect(app.tapFeedback.tapCount, 1);

      await finger.turn(-into * 0.02);
      expect(textsIn(heldReadout)[1], into < 0 ? '0:01:00' : '1:39:00');
      await finger.turn(into * 0.02);
      expect(app.tapFeedback.tapCount, 2);
      await finger.cancel();
    });
  }

  for (final isReleased in [true, false]) {
    testWidgets('#404 AC-10: a still hold past the runtime offers to finish, '
        'and ${isReleased ? 'a release' : 'a cancel'} does', (tester) async {
      final app = await startOnPhone(tester, minutes(99, 50));
      final finger = await DotFinger.hold(tester);
      await tickTo(tester, app, minutes(100, 20));
      expectHeld(tester, ['Release to finish', '1:40:00']);
      expect(timerPlayback(tester).status, PlaybackStatus.playing);

      isReleased ? await finger.release() : await finger.cancel();
      expect(timerPlayback(tester).status, PlaybackStatus.finished);
    });
  }

  testWidgets('#404 AC-11: with no runtime the drag stops at the last scare '
      'and never finishes', (tester) async {
    final app = await startOnPhone(tester, minutes(45), movie: endlessMovie);
    final finger = await DotFinger.hold(tester);
    await finger.turn(0.3);
    expectHeld(tester, ['Elapsed', '0:50:00', 'No more warnings']);
    await finger.release();

    expect(app.clock.elapsed, minutes(50));
    expect(timerPlayback(tester).status, PlaybackStatus.playing);
    expect(app.alert.warned, isEmpty);
  });

  testWidgets('#404 AC-11: with no runtime a hold past the last scare turns '
      'back from the last scare', (tester) async {
    final app = await startOnPhone(tester, minutes(45), movie: endlessMovie);
    await tickTo(tester, app, minutes(55));
    final finger = await DotFinger.hold(tester);
    expectHeld(tester, ['Elapsed', '0:55:00', 'No more warnings']);

    await finger.turn(-0.02);
    expect(textsIn(heldReadout)[1], '0:49:00');
    await finger.release();
  });

  testWidgets('#404 AC-32: rapid holds and taps after a release each work', (
    tester,
  ) async {
    final app = await startOnPhone(tester, minutes(25));
    final first = await DotFinger.hold(tester);
    await first.turn(0.05);
    await first.gesture.up();
    await tester.pump();
    final second = await DotFinger.hold(tester);
    await second.turn(0.05);
    await second.gesture.up();
    await tester.pump();
    expect(app.clock.elapsed, minutes(35));

    await tester.tap(find.text('+30 s'));
    await tapPlaybackControl(tester);
    expect(app.clock.elapsed, minutes(35) + seconds(30));
    expect(timerPlayback(tester).status, PlaybackStatus.paused);
    expect(app.tapFeedback.tapCount, 4);
  });
}
