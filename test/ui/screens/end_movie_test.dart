import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'end_movie_harness.dart';

void main() {
  testWidgets('AC-1: End while playing opens the sheet, nothing changes', (
    tester,
  ) async {
    await startWatching(tester, endMovie);

    await openEndSheet(tester);

    expect(find.text(EndMovieSheet.heading), findsOneWidget);
    expect(find.text(EndMovieSheet.body(endMovie.title)), findsOneWidget);
    expect(selectionOf(tester).value, same(endMovie));
    expect(playbackOf(tester).status, PlaybackStatus.playing);
  });

  testWidgets('AC-2: End shows while paused and opens the sheet', (
    tester,
  ) async {
    await startWatching(tester, endMovie);
    await tapPlaybackControl(tester);
    expect(endMenu, findsOneWidget);

    await openEndSheet(tester);

    expect(endSheet, findsOneWidget);
    expect(playbackOf(tester).status, PlaybackStatus.paused);
  });

  testWidgets('AC-3: a finished movie has no End, only Back to movies', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);

    await tickTo(tester, app, endRuntime);

    expect(endMenu, findsNothing);
    expect(backToMovies, findsOneWidget);
  });

  testWidgets('AC-5: confirming ends the session after the exit', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, seconds(30));
    await openEndSheet(tester);

    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    expect(app.clock.elapsed, Duration.zero);
    expect(nowPlayingBars, findsNothing);
  });

  testWidgets('AC-6: confirming End on a paused movie ends it', (tester) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, seconds(30));
    await tapPlaybackControl(tester);
    await openEndSheet(tester);

    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();

    expect(selectionOf(tester).value, isNull);
    expect(app.clock.isRunning, isFalse);
    expect(playbackOf(tester).hasStarted, isFalse);
  });

  testWidgets('AC-7: Back to movies ends a finished movie with no sheet', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, endRuntime);

    await tester.tap(backToMovies);
    await tester.pump();
    expect(endSheet, findsNothing);
    await tester.pumpAndSettle();

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
  });

  testWidgets('AC-8: after End the same movie starts again from 0:00', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, seconds(90));
    await openEndSheet(tester);
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();
    expect(nowPlayingBars, findsNothing);

    await app.openMovie(tester, endMovie.title);
    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
    await watchMovie(tester);

    expect(playbackOf(tester).elapsed, Duration.zero);
    expect(playbackOf(tester).nextJumpScare, same(endMovie.jumpScares.first));
    expect(playbackOf(tester).progress, 0);
  });
}
