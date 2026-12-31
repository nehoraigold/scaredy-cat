import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import '../ui/timer_harness.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

void main() {
  testWidgets('#402 AC-1: a playing movie comes back where it is now, and '
      'plays on', (tester) async {
    final app = RestoringApp();
    await app.save();

    await app.launch(tester, away: seconds(30));

    expect(timer, findsOneWidget);
    expect(find.text(sessionMovie.title), findsOneWidget);
    expect(elapsedLine(seconds(90)), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);

    await app.playTo(tester, seconds(95));
    expect(elapsedLine(seconds(95)), findsOneWidget);
  });

  testWidgets('#402 AC-2: the time spent waiting for the list counts', (
    tester,
  ) async {
    final app = RestoringApp();
    final list = app.harness.reader.held = Completer();
    await app.save();
    await app.launch(tester, away: seconds(30));
    expect(timer, findsNothing);

    app.harness.wallClock.advance(seconds(20));
    list.complete();
    await tester.pump();

    expect(elapsedLine(seconds(110)), findsOneWidget);
  });

  testWidgets('#402 AC-4: a phone clock moved back never moves it back', (
    tester,
  ) async {
    final app = RestoringApp();
    await app.save();

    await app.launch(tester, away: -const Duration(hours: 2));

    expect(elapsedLine(seconds(60)), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
  });

  testWidgets('#402 AC-5: a paused movie comes back paused however long ago, '
      'and warns only once it plays', (tester) async {
    final app = RestoringApp();
    await app.save(isPlaying: false);
    app.scheduler.pending = [app.harness.wallClock.current];

    await app.launch(tester, away: const Duration(days: 30));
    app.harness.clock.tickAt(seconds(200));
    await app.harness.reopenAfter(tester, seconds(30));
    await tester.pumpAndSettle();

    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expect(elapsedLine(seconds(60)), findsOneWidget);
    expect(app.buzzes, isEmpty);
    expect(app.scheduler.scheduled, isEmpty);
    expect(app.scheduler.pending, isEmpty);

    await tapPlaybackControl(tester);
    await app.playTo(tester, firstScare);
    expect(app.buzzes, [(firstScare, seconds(117))]);
  });

  testWidgets('#402 AC-6: the saved movie opens, not the first in the list', (
    tester,
  ) async {
    final second = movieWithScaresAt('Movie B', [firstScare]);
    final app = RestoringApp(movies: [sessionMovie, second]);
    await app.save(movieId: second.id);

    await app.launch(tester);

    expect(timer, findsOneWidget);
    expect(find.text(second.title), findsOneWidget);
    expect(selectionOf(tester).value, second);
  });

  testWidgets('#402 AC-7: past the last scare it says so, with nothing under '
      'the ring', (tester) async {
    final app = RestoringApp();
    await app.save(position: seconds(360));

    await app.launch(tester);

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(find.byType(NextScareDetails), findsNothing);
  });

  testWidgets('#402 AC-7: close to a scare it says so, with its details', (
    tester,
  ) async {
    final app = RestoringApp();
    await app.save(position: seconds(115));

    await app.launch(tester);

    expect(find.text(PlaybackPhaseLabel.imminent), findsOneWidget);
    expect(find.byType(NextScareDetails), findsOneWidget);
  });

  testWidgets('#402 AC-27: under Major only, a minor scare still ahead brings '
      'a movie with no runtime back', (tester) async {
    final movie = movieWithTypedScares({
      firstScare.inSeconds: JumpScareType.major,
      secondScare.inSeconds: JumpScareType.minor,
    });
    final app = RestoringApp(movies: [movie]);
    await app.harness.preferenceStore.writeBool(
      ScareFilterPreference.key,
      value: true,
    );
    await app.save(movieId: movie.id, position: seconds(180));

    await app.launch(tester);

    expect(timer, findsOneWidget);
    expect(elapsedLine(seconds(180)), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
  });

  for (final isPlaying in [true, false]) {
    testWidgets('#402 AC-8: a restored session is saved again, so it keeps '
        'coming back right (playing: $isPlaying)', (tester) async {
      final app = RestoringApp();
      await app.save(isPlaying: isPlaying);
      await app.launch(tester, away: seconds(10));

      for (final launches in [2, 3]) {
        await app.relaunch(tester, away: seconds(10));

        final away = isPlaying ? seconds(10 * launches) : Duration.zero;
        expect(elapsedLine(seconds(60) + away), findsOneWidget);
        expect(playbackOf(tester).isPlaying, isPlaying);
      }
    });
  }
}
