import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';

import '../../composition_root/restoring_app.dart';
import '../../fakes/scare_at.dart';
import '../components/drawn_ring.dart';
import '../timer_harness.dart';
import 'next_scare_harness.dart';
import 'ring_marks_harness.dart';
import 'warning_test_harness.dart';

/// Each state of [markedMovie]'s timer: the second it's at, whether it's
/// paused there, its label, and the ring's value with spoiler-free off.
const _states = [
  (10, false, PlaybackPhaseLabel.next, '10%, 3 jump scares ahead'),
  (30, true, PlaybackPhaseLabel.paused, '30%, 2 jump scares ahead'),
  (16, false, PlaybackPhaseLabel.imminent, '16%, 3 jump scares ahead'),
  (80, false, PlaybackPhaseLabel.noMore, '80%, no jump scares ahead'),
  (100, false, PlaybackPhaseLabel.finished, '100%, no jump scares ahead'),
];

Finder _paintIn(Type ring) =>
    find.descendant(of: find.byType(ring), matching: find.byType(CustomPaint));

void main() {
  testWidgets('#405 AC-16: with Spoiler-free never chosen, every scare is '
      'marked and counted from the start', (tester) async {
    await startWatching(tester, markedMovie);

    expectRing(
      tester,
      marks: markedMovieMarks,
      value: '0%, 3 jump scares ahead',
    );
  });

  for (final (second, isPaused, label, value) in _states) {
    for (final spoilerFree in [true, false]) {
      testWidgets('#405 ${spoilerFree ? 'AC-17: on' : 'AC-18: off'}, "$label" '
          '${spoilerFree ? 'shows no' : 'shows every'} mark', (tester) async {
        await startTimerAt(
          tester,
          second,
          movie: markedMovie,
          spoilerFree: spoilerFree,
        );
        if (isPaused) await tapPlaybackControl(tester);

        expect(find.text(label), findsOneWidget);
        expectRing(
          tester,
          marks: spoilerFree ? const [] : markedMovieMarks,
          value: spoilerFree ? '$second%' : value,
        );
        if (spoilerFree) expectNothingAhead(tester);
      });
    }
  }

  testWidgets('#405 AC-22: only minor scares under Major only: no marks, and '
      'no major ones ahead', (tester) async {
    await startTimerAt(
      tester,
      10,
      movie: movieWithTypedScares({
        50: JumpScareType.minor,
      }, runtime: seconds(100)),
      majorOnly: true,
    );

    expectRing(
      tester,
      marks: const [],
      value: '10%, no major jump scares ahead',
    );
  });

  for (final spoilerFree in [false, true]) {
    testWidgets('#405 AC-24: no runtime, spoiler-free '
        '${spoilerFree ? 'on: no mark' : 'off: the last mark is'} at 12 '
        "o'clock all along", (tester) async {
      final app = await startTimerAt(
        tester,
        0,
        movie: movieWithTypedScares({
          20: JumpScareType.minor,
          40: JumpScareType.major,
        }),
        spoilerFree: spoilerFree,
      );

      for (final second in [0, 30, 40, 50]) {
        await tickToSecond(tester, app, second);

        if (spoilerFree) {
          expectNothingAhead(tester);
          continue;
        }
        final ring = drawnRing(tester);
        expect(ring.lines, hasLength(2));
        expectLine(
          ring.lines.last,
          from: ring.pointAt(0, 152),
          to: ring.pointAt(0, 174),
          width: 4,
        );
      }
    });
  }

  testWidgets('#405 AC-25: a restored session marks every scare, and counts '
      'only those left', (tester) async {
    final app = RestoringApp(movies: [markedMovie]);
    await app.save(movieId: markedMovie.id, position: seconds(20));

    await app.launch(tester, away: seconds(10));
    await tester.pumpAndSettle();

    expectRing(
      tester,
      marks: markedMovieMarks,
      value: '30%, 2 jump scares ahead',
    );
  });

  testWidgets("#405 AC-28: the now-playing bar's ring has no marks", (
    tester,
  ) async {
    final app = await startTimerAt(tester, 10, movie: markedMovie);
    await app.systemBack(tester);

    expect(
      _paintIn(NowPlayingProgressRing),
      paintsExactlyCountTimes(#drawLine, 0),
    );
  });

  testWidgets("#405 AC-28: the warning test's ring has no marks", (
    tester,
  ) async {
    final app = await pumpWarningTest(tester);
    await sendTest(tester);

    final painter = tester
        .widgetList<CustomPaint>(_paintIn(WarningTestCountdown))
        .map((paint) => paint.painter)
        .whereType<TimerRingPainter>()
        .single;
    expect(DrawnRing(painter).lines, isEmpty);
    await app.unmount(tester);
  });
}
