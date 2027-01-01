import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final nowPlayingMovie = movieWithScaresAt('Movie A', [
  seconds(130),
  seconds(4000),
], runtime: seconds(5000));
final otherMovie = movieWithScaresAt('Movie B', [seconds(8)]);

final nowPlayingBar = find.byType(NowPlayingBar);

PlaybackController playbackOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// Starts [movie] (by default [nowPlayingMovie]) at [elapsed] and goes back
/// to the movie list, where the bar shows. The tap count starts back at zero.
/// [buildInfo] is what About shows.
Future<AppHarness> playThenLeave(
  WidgetTester tester, {
  Movie? movie,
  Duration elapsed = const Duration(seconds: 5),
  BuildInfo buildInfo = BuildInfo.unknown,
}) async {
  final watched = movie ?? nowPlayingMovie;
  final app = AppHarness([watched, otherMovie])..buildInfo = buildInfo;
  await app.pump(tester);
  await app.openMovie(tester, watched.title);
  await watchMovie(tester);
  app.tapFeedback.reset();
  app.clock.tickAt(elapsed);
  await tester.pump();
  await app.systemBack(tester);
  return app;
}

/// Taps the bar and waits for the movie route.
Future<void> tapBar(WidgetTester tester) async {
  await tester.tap(nowPlayingBar);
  await tester.pumpAndSettle();
}
