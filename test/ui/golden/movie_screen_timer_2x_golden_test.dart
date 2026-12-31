import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

/// Its last scare is at 1:05 and its runtime is 1:30, like the 1x timer
/// goldens.
final _movie = _haunting(_scares, runtime: _runtime);

/// The same scares with no runtime: since #251 only such a movie disables
/// the forward arrow, at its last scare.
final _noRuntime = _haunting(_scares);

final _scares = [seconds(5), seconds(65)];

final _runtime = seconds(90);

/// A scare more than an hour in, so the countdown reads h:mm:ss.
final _long = _haunting([const Duration(hours: 1, minutes: 23, seconds: 45)]);

Movie _haunting(List<Duration> scares, {Duration? runtime}) =>
    movieWithScaresAt(
      'The Haunting',
      scares,
      runtime: runtime,
      description: goldenScareDescription,
    );

final _screen = find.byType(MovieScreen);

/// Plays to [elapsed] at 2x text, with the controls pinned at the bottom.
Future<void> _playTo(
  WidgetTester tester,
  Duration elapsed, {
  Movie? movie,
}) async {
  final shown = movie ?? _movie;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = AppHarness([shown]);
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  await watchMovie(tester);
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    'AC-17, #108 AC-32: playing at 2x text, the control is fully on screen',
    goldenFile: 'goldens/movie_screen_playing_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(23)),
  );

  testGolden(
    'AC-18, #106 AC-9: paused at 2x text',
    goldenFile: 'goldens/movie_screen_paused_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      await _playTo(tester, seconds(23));
      await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-18, #505 AC-30: at 0:00 and 2x text, the back arrow is disabled',
    goldenFile: 'goldens/movie_screen_adjust_at_start_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, Duration.zero),
  );

  testGolden(
    'AC-18, #251 AC-9, #505 AC-30: at the last scare of a movie with no '
    'runtime and 2x text, the forward arrow is disabled',
    goldenFile: 'goldens/movie_screen_adjust_at_end_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(65), movie: _noRuntime),
  );

  testGolden(
    '#245 AC-12: an h:mm:ss countdown at 2x text scales down inside the ring',
    goldenFile: 'goldens/movie_screen_countdown_hours_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, Duration.zero, movie: _long),
  );

  testGolden(
    '#106 AC-9: finished at 2x text, Back to movies is pinned',
    goldenFile: 'goldens/movie_screen_finished_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _runtime),
  );
}
