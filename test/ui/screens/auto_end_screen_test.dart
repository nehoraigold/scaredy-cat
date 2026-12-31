import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/session_auto_end.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'end_movie_harness.dart';

final _other = movieWithScaresAt('Other', [seconds(5)]);

/// Starts [endMovie] from a list that also has [_other], then goes back to
/// the list.
Future<AppHarness> _watchThenLeave(WidgetTester tester) async {
  final app = AppHarness([endMovie, _other]);
  await app.pump(tester);
  await app.openMovie(tester, endMovie.title);
  await watchMovie(tester);
  await app.systemBack(tester);
  return app;
}

void main() {
  testWidgets('AC-21: finishing on the timer shows finished, then the timer '
      'pops once when the minute is up', (tester) async {
    final app = await startWatching(tester, endMovie);

    await tickTo(tester, app, endRuntime);
    expect(app.autoEndTimer.delays, [SessionAutoEnd.delay]);
    expect(endMenu, findsNothing);
    expect(endSheet, findsNothing);
    expect(app.hapticDevice.vibrations, 0);
    expect(find.byType(MovieScreen), findsOneWidget);

    app.autoEndTimer.fire();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(nowPlayingBars, findsNothing);
  });

  testWidgets('AC-22: on the list, auto-end just hides the now-playing bar', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await app.systemBack(tester);
    expect(nowPlayingBars, findsOneWidget);
    await tickTo(tester, app, endRuntime);

    app.autoEndTimer.fire();
    await tester.pumpAndSettle();

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(AppShell), findsOneWidget);
    expect(nowPlayingBars, findsNothing);
    expect(selectionOf(tester).value, isNull);
  });

  testWidgets('AC-24: watching another movie while one plays still asks', (
    tester,
  ) async {
    final app = await _watchThenLeave(tester);

    await app.openMovie(tester, _other.title);
    await openSwitchSheet(tester);
    expect(find.byType(SwitchMovieSheet), findsOneWidget);
    await chooseOnSwitchSheet(tester);
    await tester.tap(find.text(ReadyScreen.startLabel));
    await tester.pumpAndSettle();

    expect(selectionOf(tester).value, same(_other));
  });

  testWidgets('AC-24: watching another movie cancels the old auto-end', (
    tester,
  ) async {
    final app = await _watchThenLeave(tester);
    await tickTo(tester, app, endRuntime);
    expect(app.autoEndTimer.isPending, isTrue);

    await app.openMovie(tester, _other.title);
    await watchMovie(tester);

    expect(selectionOf(tester).value, same(_other));
    expect(app.autoEndTimer.isPending, isFalse);
  });

  testWidgets('AC-30: auto-end during the Back to movies exit pops once', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, endRuntime);

    await tester.tap(backToMovies);
    await tester.pump();
    app.autoEndTimer.fire();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
  });

  for (final confirm in [true, false]) {
    testWidgets('AC-31: auto-end with the sheet open pops nothing; closing '
        'it (${confirm ? 'End' : 'Keep'}) leaves no live session', (
      tester,
    ) async {
      final app = await startWatching(tester, endMovie);
      await tickTo(tester, app, endRuntime - seconds(1));
      await openEndSheet(tester);
      await tickTo(tester, app, endRuntime);

      app.autoEndTimer.fire();
      await tester.pumpAndSettle();
      expect(endSheet, findsOneWidget);
      await tester.tap(confirm ? confirmEnd : keepWatching);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(selectionOf(tester).value, isNull);
      expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    });
  }

  testWidgets('AC-32: confirming End on the frame the movie finishes', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, endRuntime - seconds(1));
    await openEndSheet(tester);

    app.clock.tickAt(endRuntime);
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
    expect(app.autoEndTimer.isPending, isFalse);
  });

  testWidgets('AC-34: with nothing selected no End shows anywhere', (
    tester,
  ) async {
    final app = AppHarness([endMovie]);
    await app.pump(tester);
    expect(endMenu, findsNothing);

    await app.openMovie(tester, endMovie.title);
    selectionOf(tester).clear();
    await tester.pumpAndSettle();

    expect(endMenu, findsNothing);
    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
  });
}
