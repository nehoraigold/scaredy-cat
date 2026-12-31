import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/adjust_time_row_finders.dart';
import '../pump_each_frame.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'next_scare_harness.dart';
import 'ring_marks_harness.dart';
import 'timer_ring_harness.dart' show ringPainter;

void _expectMarks(WidgetTester tester, String value) =>
    expectRing(tester, marks: markedMovieMarks, value: value);

void main() {
  for (final stored in [false, true]) {
    testWidgets('#405 AC-19: with ${stored ? 'on' : 'off'} stored, nothing '
        'shows before the read, and then ${stored ? 'nothing' : 'the marks'}', (
      tester,
    ) async {
      final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
      await store.writeBool(SpoilerFreePreference.key, value: stored);
      final app = AppHarness([markedMovie], preferenceStore: store);
      await app.pump(tester);
      await app.openMovie(tester, markedMovie.title);
      await openReadyScreen(tester);
      await tester.tap(find.text(ReadyScreen.startLabel));
      await pumpEachFrame(tester, () => expectNothingAhead(tester));
      app.clock.tickAt(seconds(10));
      await pumpEachFrame(tester, () => expectNothingAhead(tester));
      expectRing(tester, marks: const [], value: '10%');

      store.release();
      if (stored) {
        await pumpEachFrame(tester, () => expectNothingAhead(tester));
      }
      await tester.pumpAndSettle();

      stored
          ? expectRing(tester, marks: const [], value: '10%')
          : _expectMarks(tester, '10%, 3 jump scares ahead');
    });
  }

  for (final isPaused in [false, true]) {
    testWidgets('#405 AC-20: flipping Spoiler-free on a '
        '${isPaused ? 'paused' : 'playing'} timer hides and shows the marks '
        'and the count together', (tester) async {
      await startTimerAt(tester, 30, movie: markedMovie);
      if (isPaused) await tapPlaybackControl(tester);
      final spoilerFree = spoilerFreeOf(tester);

      await spoilerFree.choose(value: true);
      await tester.pump();
      expectRing(tester, marks: const [], value: '30%');

      await spoilerFree.choose(value: false);
      await tester.pump();
      _expectMarks(tester, '30%, 2 jump scares ahead');

      final flips = [
        for (final isOn in [true, false, true, false, true])
          spoilerFree.choose(value: isOn),
      ];
      await Future.wait(flips);
      await tester.pump();
      expectRing(tester, marks: const [], value: '30%');
    });
  }

  testWidgets('#405 AC-21: while paused, Major only takes the minor mark and '
      'its count away, and All scares brings them back', (tester) async {
    await startTimerAt(tester, 30, movie: markedMovie);
    await tapPlaybackControl(tester);
    final filter = tester
        .element(find.byType(MaterialApp))
        .read<ScareFilterPreference>();

    await filter.chooseFilter(ScareFilter.majorOnly);
    await tester.pump();
    expectRing(
      tester,
      marks: const [majorMark, unknownMark],
      value: '30%, 1 major jump scare ahead',
    );

    await filter.chooseFilter(ScareFilter.all);
    await tester.pump();
    _expectMarks(tester, '30%, 2 jump scares ahead');
  });

  testWidgets('#405 AC-23: moving over a scare changes the count and never '
      'the marks, up to the end', (tester) async {
    await startTimerAt(tester, 20, movie: markedMovie);
    final [back30, back15, forward15, forward30] = adjustLabels;

    for (final (label, value) in [
      (forward15, '35%, 2 jump scares ahead'),
      (back15, '20%, 3 jump scares ahead'),
      (forward30, '50%, 1 jump scare ahead'),
      (back30, '20%, 3 jump scares ahead'),
      (forward30, '50%, 1 jump scare ahead'),
      (forward30, '80%, no jump scares ahead'),
      (forward30, '100%, no jump scares ahead'),
    ]) {
      await tester.tap(find.text(label));
      await tester.pump();

      _expectMarks(tester, value);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('#405 AC-23: five quick taps on +30 s end on the right count', (
    tester,
  ) async {
    final movie = movieWithScaresAt('Long', [
      for (final second in [30, 100, 160, 200]) seconds(second),
    ], runtime: seconds(400));
    await startTimerAt(tester, 0, movie: movie);
    final marks = ringPainter(tester).marks;

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text(adjustLabels.last));
    }
    await tester.pump();

    expectRing(tester, marks: marks, value: '38%, 2 jump scares ahead');
    await tester.pumpAndSettle();
  });

  testWidgets('#405 AC-26: passing a scare drops the count and announces '
      'nothing', (tester) async {
    final app = await startTimerAt(tester, 24, movie: markedMovie);
    _expectMarks(tester, '24%, 3 jump scares ahead');
    final announced = recordAnnouncements(tester);

    await tickToSecond(tester, app, 25);

    _expectMarks(tester, '25%, 2 jump scares ahead');
    expect(announced, isEmpty);
  });

  testWidgets('#405 AC-27: tapping a mark does nothing', (tester) async {
    final app = await startTimerAt(tester, 10, movie: markedMovie);
    app.tapFeedback.reset();
    final calls = recordPlatformCalls(tester);
    final ring = tester.getRect(find.byType(TimerRing));

    await tester.tapAt(ring.centerRight - Offset(ring.width * 12 / 350, 0));
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
    expect(calls, isEmpty);
    expect(app.clock.elapsed, seconds(10));
    expect(app.clock.isRunning, isTrue);
    _expectMarks(tester, '10%, 3 jump scares ahead');
  });
}
