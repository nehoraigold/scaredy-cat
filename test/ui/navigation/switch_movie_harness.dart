import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../app_harness.dart';
import '../watch_movie.dart';
import 'now_playing_harness.dart';

/// Movie A ([nowPlayingMovie]) is playing, or paused when [paused], at
/// [elapsed], and Movie B's ([otherMovie]) screen is open.
Future<AppHarness> browseOtherWhilePlaying(
  WidgetTester tester, {
  Duration elapsed = const Duration(seconds: 5),
  bool paused = false,
}) async {
  final app = await playThenLeave(tester, elapsed: elapsed);
  if (paused) playbackOf(tester).pause();
  await tester.pump();
  await app.openMovie(tester, otherMovie.title);
  return app;
}

/// [browseOtherWhilePlaying], then Watch Movie, which opens the sheet.
Future<AppHarness> openSheetOverOther(
  WidgetTester tester, {
  bool paused = false,
}) async {
  final app = await browseOtherWhilePlaying(tester, paused: paused);
  await openSwitchSheet(tester);
  return app;
}

MovieSelection selectionOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<MovieSelection>();

/// The movie whose Movie screen is on top.
Movie shownMovie(WidgetTester tester) =>
    tester.widget<MovieScreen>(find.byType(MovieScreen).last).movie;

final switchSheet = find.byType(SwitchMovieSheet);

/// The timer on top is [otherMovie]'s, and it's running.
void expectOtherPlaying(WidgetTester tester) {
  expect(shownMovie(tester), same(otherMovie));
  expect(find.byType(MovieTimerLayout), findsOneWidget);
  expect(selectionOf(tester).value, same(otherMovie));
  expect(playbackOf(tester).status, PlaybackStatus.playing);
}
