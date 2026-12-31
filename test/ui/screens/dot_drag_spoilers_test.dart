import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/long_movies.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'dot_drag_harness.dart';
import 'next_scare_harness.dart';
import 'timer_ring_harness.dart';

const _knock = 'A knock';
const _face = 'A face';

/// 1:40:00 long: a major scare at 10:00, a minor one at 30:00 and a major one
/// at 50:00.
final _typed = buildMovie(
  title: 'Boo',
  runtime: minutes(100),
  jumpScares: [
    JumpScare(
      time: minutes(10),
      description: doorSlams,
      type: JumpScareType.major,
    ),
    JumpScare(
      time: minutes(30),
      description: _knock,
      type: JumpScareType.minor,
    ),
    JumpScare(time: minutes(50), description: _face, type: JumpScareType.major),
  ],
);

final _buttonLabels = {'−30 s', '−15 s', '+15 s', '+30 s'};

/// Checks that the timer shows the dragged [time] and nothing about a scare,
/// to eyes or to screen readers.
void _expectOnlyElapsed(WidgetTester tester, String time) {
  expect(timerTexts().where((text) => !_buttonLabels.contains(text)), [
    'Boo',
    'Elapsed',
    time,
  ]);
  expectNoDetails(tester);
  expect(ringPainter(tester).isImminent, isFalse);
  expect(ringPainter(tester).marks, isEmpty);
  expect(
    spokenTexts().where(
      (text) =>
          text.toLowerCase().contains(RegExp('scare|warning|major|minor')),
    ),
    isEmpty,
  );
}

/// Everything the timer shows and says along the same drag from 5:00.
Future<List<Object>> _shownWhileDragging(
  WidgetTester tester,
  AppHarness app,
) async {
  final finger = await DotFinger.hold(tester);
  final shown = <Object>[];
  for (final turns in [0.0, 0.2, 0.3, 0.6, -1.2]) {
    await finger.turn(turns);
    final ring = ringPainter(tester);
    shown.addAll([
      ...timerTexts(),
      ...spokenTexts(),
      (ring.progress, ring.isImminent, ring.marks.length),
    ]);
  }
  await finger.cancel();
  await app.unmount(tester);
  return shown;
}

void main() {
  for (final isPaused in [false, true]) {
    testWidgets('#404 AC-15: spoiler-free on, paused $isPaused, a hold shows '
        'only the elapsed time, and a release brings the rest back', (
      tester,
    ) async {
      await startOnPhone(
        tester,
        minutes(9, 51),
        movie: _typed,
        spoilerFree: true,
        isPaused: isPaused,
      );
      expect(ringPainter(tester).isImminent, isTrue);
      expect(find.text('00:09'), findsOneWidget);

      final finger = await DotFinger.hold(tester);
      _expectOnlyElapsed(tester, '0:09:51');
      for (final (position, time) in [
        (minutes(29, 55), '0:29:55'),
        (minutes(70), '1:10:00'),
        (minutes(20), '0:20:00'),
      ]) {
        final from = timerPositionOf(tester);
        await finger.turn((position - from).inSeconds / 6000);
        _expectOnlyElapsed(tester, time);
      }
      await finger.release();

      expectDetails(tester, icon: JumpScareType.minor, description: null);
      expect(find.text('10:00'), findsOneWidget);
      expect(
        find.text(
          isPaused ? PlaybackPhaseLabel.paused : PlaybackPhaseLabel.next,
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('#404 AC-16: with spoiler-free on, movies with different scares '
      'look and sound the same while held', (tester) async {
    Movie movieWith(List<Duration> times) =>
        movieWithScaresAt('Same', times, runtime: minutes(100));

    final [three, one] = [
      for (final times in [
        [minutes(10), minutes(30), minutes(50)],
        [minutes(99)],
      ])
        await _shownWhileDragging(
          tester,
          await startOnPhone(
            tester,
            minutes(5),
            movie: movieWith(times),
            spoilerFree: true,
          ),
        ),
    ];
    final none = await _shownWhileDragging(
      tester,
      await startScareless(
        tester,
        movieWith([]),
        minutes(5),
        spoilerFree: true,
      ),
    );

    expect(three, none);
    expect(one, none);
  });

  testWidgets('#404 AC-17: until the saved spoiler-free choice is read, a hold '
      'gives nothing away', (tester) async {
    for (final (movie, canGrab) in [(longMovie, true), (endlessMovie, false)]) {
      final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
      await store.writeBool(SpoilerFreePreference.key, value: false);
      final app = AppHarness([movie], preferenceStore: store);
      await app.pump(tester);
      await app.openMovie(tester, movie.title);
      await watchMovie(tester);
      await tickTo(tester, app, minutes(25));

      final finger = await DotFinger.hold(tester);
      canGrab
          ? expectHeld(tester, ['Elapsed', '0:25:00'])
          : expectNotHeld(tester);

      await finger.release();
      store.release();
      await tester.pumpAndSettle();
      await app.unmount(tester);
    }
  });

  testWidgets('#404 AC-18: with spoiler-free off, the next scare follows the '
      'dragged time', (tester) async {
    await startOnPhone(tester, minutes(5), movie: _typed);
    final finger = await DotFinger.hold(tester);
    expect(ringPainter(tester).marks, hasLength(3));

    for (final (position, line, icon, description) in [
      (minutes(5), 'Next scare in 05:00', JumpScareType.major, doorSlams),
      (minutes(9, 49), 'Next scare in 00:11', JumpScareType.major, doorSlams),
      (minutes(9, 51), 'Jump scare now', JumpScareType.major, doorSlams),
      (minutes(10), 'Next scare in 20:00', JumpScareType.minor, _knock),
      (minutes(49), 'Next scare in 01:00', JumpScareType.major, _face),
      (minutes(50), 'No more warnings', null, null),
    ]) {
      final from = timerPositionOf(tester);
      await finger.turn((position - from).inSeconds / 6000);

      expect(textsIn(heldReadout).last, line);
      expectDetails(tester, icon: icon, description: description);
      expect(ringPainter(tester).marks, hasLength(3));
      expect(ringPainter(tester).isImminent, line == 'Jump scare now');
    }
    await finger.release();
  });

  testWidgets('#404 AC-18: an imminent scare is red, and paused reads the same '
      'as playing', (tester) async {
    await startOnPhone(tester, minutes(9, 51), movie: _typed, isPaused: true);
    final finger = await DotFinger.hold(tester);

    expectHeld(tester, ['Elapsed', '0:09:51', 'Jump scare now']);
    final colors = Theme.of(tester.element(heldReadout)).colorScheme;
    final line = tester.widget<Text>(find.text(PlaybackPhaseLabel.imminent));
    expect(line.textSpan!.style!.color, colors.error);
    await finger.release();
  });

  testWidgets('#404 AC-19: under Major only the line says so and skips the '
      'minor scares', (tester) async {
    await startOnPhone(tester, minutes(5), movie: _typed, majorOnly: true);
    final finger = await DotFinger.hold(tester);
    await finger.turn(0.05);

    expect(textsIn(heldReadout).last, 'Next major scare in 40:00');
    await finger.release();
  });

  testWidgets('#404 AC-19: a scare an hour away reads h:mm:ss', (tester) async {
    await startOnPhone(
      tester,
      minutes(5),
      movie: longMovieWithScaresAt([minutes(80)]),
    );
    final finger = await DotFinger.hold(tester);

    expect(textsIn(heldReadout).last, 'Next scare in 1:15:00');
    await finger.release();
  });

  testWidgets('#404 AC-19: a movie with no scares has no more warnings', (
    tester,
  ) async {
    await startScareless(tester, longMovieWithScaresAt([]), minutes(5));
    final finger = await DotFinger.hold(tester);

    expectHeld(tester, ['Elapsed', '0:05:00', 'No more warnings']);
    await finger.release();
  });
}
