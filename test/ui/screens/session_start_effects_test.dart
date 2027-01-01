import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../watch_movie.dart';
import 'movie_warning_cards_harness.dart' show openWarnedMovie;

Future<AppHarness> _watch(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await watchMovie(tester);
  return app;
}

void main() {
  for (final first in [Duration.zero, seconds(2)]) {
    testWidgets('#524 AC-18: a scare at $first, inside the lead time, warns '
        'exactly once', (tester) async {
      final movie = movieWithScaresAt('Early', [first, seconds(600)]);
      final app = await _watch(tester, movie);

      for (final elapsed in [1, 2, 3, 4]) {
        app.clock.tickAt(seconds(elapsed));
        await tester.pump();
      }

      expect(app.alert.warned, [movie.jumpScares.first]);
    });
  }

  testWidgets('#524 AC-19: started too early, pausing and moving back to 0:00 '
      'warns about the scare again', (tester) async {
    final movie = movieWithScaresAt('Trailers', [seconds(8), seconds(600)]);
    final app = await _watch(tester, movie);
    app.clock.tickAt(seconds(5));
    await tester.pump();
    expect(app.alert.warned, hasLength(1));

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();
    await tester.tap(skipBack);
    await tester.pump();
    expect(playbackOf(tester).elapsed, Duration.zero);
    await tester.tap(find.byTooltip(PlaybackControl.playLabel));
    await tester.pump();

    app.clock.tickAt(seconds(4));
    expect(app.alert.warned, hasLength(1));
    app.clock.tickAt(seconds(5));
    expect(app.alert.warned, [movie.jumpScares.first, movie.jumpScares.first]);
    await tester.pumpAndSettle();
  });

  testWidgets('#524 AC-20: leaving the app right after Watch Movie schedules '
      "this movie's warnings", (tester) async {
    final movie = movieWithScaresAt('Scary', [seconds(600), seconds(900)]);
    final app = await openWarnedMovie(
      tester,
      movie: movie,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );
    await tester.tap(watchButton);
    final tappedAt = DateTime.now();

    app.appUse.leave();
    await tester.pumpAndSettle();

    // Each warning comes 3 s before its scare.
    final pending = app.backgroundWarningScheduler.pending;
    expect(pending, hasLength(2));
    for (final (index, second) in [597, 897].indexed) {
      final off = pending[index].difference(tappedAt) - seconds(second);
      expect(off.abs(), lessThan(seconds(5)));
    }
  });

  testWidgets('#524 AC-21: a remount restores the timer Watch Movie started', (
    tester,
  ) async {
    final app = await _watch(tester, nowPlayingMovie);

    await app.remount(tester);
    await tester.pumpAndSettle();

    expect(find.byType(MovieTimerLayout), findsOneWidget);
    expect(shownMovie(tester), same(nowPlayingMovie));
  });

  testWidgets('#524 AC-21: after a switch a remount restores the new movie', (
    tester,
  ) async {
    final app = await openSheetOverOther(tester);
    await chooseOnSwitchSheet(tester);

    await app.remount(tester);
    await tester.pumpAndSettle();

    expect(find.byType(MovieTimerLayout), findsOneWidget);
    expect(shownMovie(tester), same(otherMovie));
  });
}
