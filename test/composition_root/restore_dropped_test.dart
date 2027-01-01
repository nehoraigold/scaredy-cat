import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/status/top_notice.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import '../ui/watch_movie.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

const _runtime = Duration(minutes: 10);

Future<void> _expectOpensOnMovies(WidgetTester tester, RestoringApp app) async {
  await tester.pumpAndSettle();
  expect(find.byType(MovieRow), findsWidgets);
  expect(timer, findsNothing);
  expect(nowPlayingBars, findsNothing);
  expect(find.byType(TopNotice), findsNothing);
  expect(selectionOf(tester).value, isNull);
  expect(app.buzzes, isEmpty);
  expect(app.scheduler.pending, isEmpty);
}

Future<void> _endMovie(WidgetTester tester) async {
  await openEndSheet(tester);
  await tester.tap(confirmEnd);
  await tester.pumpAndSettle();
}

/// The app with [sessionMovie] restored at 1:00, about to be ended.
Future<RestoringApp> _restored(
  WidgetTester tester, {
  RestoringApp? over,
}) async {
  final app = over ?? RestoringApp();
  await app.save();
  await app.launch(tester);
  await tester.pumpAndSettle();
  expect(timer, findsOneWidget);
  return app;
}

void main() {
  group('#402 AC-26: the app opens on Movies with no session when', () {
    Future<void> expectDropped(
      WidgetTester tester,
      Future<void> Function(RestoringApp app) prepare, {
      bool isReported = false,
    }) async {
      final app = RestoringApp();
      app.scheduler.pending = [app.harness.wallClock.current];
      await prepare(app);

      await app.launch(tester, away: seconds(58));

      expect(tester.takeException(), isReported ? isNotNull : isNull);
      await _expectOpensOnMovies(tester, app);
    }

    testWidgets('nothing is saved', (tester) async {
      await expectDropped(tester, (_) async {});
    });

    testWidgets('what is saved is corrupt', (tester) async {
      await expectDropped(
        tester,
        (app) => app.harness.preferenceStore.writeString(
          PreferenceSavedSessionStore.key,
          value: 'not a session',
        ),
        isReported: true,
      );
    });

    testWidgets('it cannot be read', (tester) async {
      await expectDropped(tester, (app) async {
        await app.save();
        app.harness.preferenceStore.failingReads.add(
          PreferenceSavedSessionStore.key,
        );
      });
    });

    for (final isPlaying in [true, false]) {
      testWidgets('its movie left the list (playing: $isPlaying)', (
        tester,
      ) async {
        await expectDropped(
          tester,
          (app) => app.save(movieId: 'gone', isPlaying: isPlaying),
        );
      });
    }
  });

  testWidgets('#402 AC-27: a movie that ended while closed does not come '
      'back', (tester) async {
    final app = RestoringApp();
    await app.save(byNotification: {firstScare, secondScare});
    app.scheduler.pending = [app.harness.wallClock.current];

    await app.launch(tester, away: _runtime);

    await _expectOpensOnMovies(tester, app);
    expect(find.text(PlaybackPhaseLabel.finished), findsNothing);
  });

  group('#402 AC-28: a session does not come back after', () {
    testWidgets('End movie', (tester) async {
      final app = RestoringApp();
      await app.launch(tester);
      await app.harness.openMovie(tester, sessionMovie.title);
      await watchMovie(tester);
      await _endMovie(tester);

      await app.relaunch(tester);

      await _expectOpensOnMovies(tester, app);
    });

    testWidgets('End movie on a restored session', (tester) async {
      final app = await _restored(tester);
      await _endMovie(tester);

      await app.relaunch(tester);

      await _expectOpensOnMovies(tester, app);
    });

    testWidgets('Back to movies', (tester) async {
      final app = await _restored(tester);
      await app.playTo(tester, _runtime);
      await tester.tap(backToMovies);
      await tester.pumpAndSettle();
      app.buzzes.clear();

      await app.relaunch(tester);

      await _expectOpensOnMovies(tester, app);
    });

    testWidgets('it ended by itself', (tester) async {
      final app = await _restored(tester);
      await app.playTo(tester, _runtime);
      app.harness.autoEndTimer.fire();
      await tester.pumpAndSettle();
      app.buzzes.clear();

      await app.relaunch(tester);

      await _expectOpensOnMovies(tester, app);
    });

    testWidgets('Watch Movie on another movie, whose session does', (
      tester,
    ) async {
      final other = movieWithScaresAt('Movie B', [firstScare]);
      final app = await _restored(
        tester,
        over: RestoringApp(movies: [sessionMovie, other]),
      );
      await app.harness.systemBack(tester);
      await app.harness.openMovie(tester, other.title);
      await openSwitchSheet(tester);
      await chooseOnSwitchSheet(tester);

      await app.relaunch(tester);
      await tester.pumpAndSettle();

      expect(timer, findsOneWidget);
      expect(selectionOf(tester).value, same(other));
    });
  });
}
