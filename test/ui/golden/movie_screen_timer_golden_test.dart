import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

/// The second scare is past a third of the way, so the ring shows clearly.
final _scares = [seconds(5), seconds(65)];

final _movie = _haunting(_scares, runtime: _runtime);

/// The same scares with no runtime: the ring runs to the last scare.
final _noRuntime = _haunting(_scares);

/// A scare more than an hour in, so the countdown reads h:mm:ss.
final _long = _haunting([const Duration(hours: 1, minutes: 23, seconds: 45)]);

Movie _haunting(List<Duration> scares, {Duration? runtime}) =>
    movieWithScaresAt(
      'The Haunting',
      scares,
      runtime: runtime,
      description: goldenScareDescription,
    );

/// Past the last scare, so the ring is still short of full after it.
final _runtime = seconds(90);

final _afterLastScare = seconds(75);

final _screen = find.byType(MovieScreen);

/// Plays [movie] to [elapsed]: 23 s reads 00:42 and 58 s reads 00:07, as in
/// the #99 mockups.
Future<void> _playTo(
  WidgetTester tester,
  Duration elapsed, {
  Movie? movie,
}) async {
  final shown = movie ?? _movie;
  final app = AppHarness([shown]);
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  await watchMovie(tester);
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

/// The timer states at the mockups' size and 1x text (#202 AC-47). The
/// drawn ones, with the mockups' content, are in
/// `timer_mockup_compare_golden_test.dart`.
void main() {
  testGolden(
    '#105 AC-6, #202 AC-15, #108 AC-32, #460 AC-29: playing, the ring runs '
    'to the runtime, with the minor type in it and the description under it',
    goldenFile: 'goldens/movie_screen_playing.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(23)),
  );

  testGolden(
    '#105 AC-6, #202 AC-16: imminent, red countdown and label, lilac dot',
    goldenFile: 'goldens/movie_screen_imminent.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(58)),
  );

  testGolden(
    '#132 AC-13, #202 AC-19, #251 AC-9: no more warnings with a runtime, the '
    'ring is not full and the forward arrow is enabled',
    goldenFile: 'goldens/movie_screen_after_last_scare.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _afterLastScare),
  );

  testGolden(
    '#132 AC-13, #251 AC-9: after the last scare with no runtime, the ring is '
    'full and the forward arrow is disabled',
    goldenFile: 'goldens/movie_screen_after_last_scare_no_runtime.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _afterLastScare, movie: _noRuntime),
  );

  testGolden(
    '#106 AC-9, #202 AC-17: paused, the label says Paused and the control '
    'shows play',
    goldenFile: 'goldens/movie_screen_paused.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) async {
      await _playTo(tester, seconds(23));
      await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#106 AC-9, #202 AC-18: finished, a check, Back to movies, a full ring',
    goldenFile: 'goldens/movie_screen_finished.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _runtime),
  );

  testGolden(
    '#202 AC-23: an h:mm:ss countdown fits inside the ring',
    goldenFile: 'goldens/movie_screen_countdown_hours.png',
    surface: mockupPhone,
    subject: _screen,
    pumpState: (tester) => _playTo(tester, Duration.zero, movie: _long),
  );

  testGolden(
    '#245 AC-12: an h:mm:ss countdown at 80 fits inside the ring at 360×640',
    goldenFile: 'goldens/movie_screen_countdown_hours_360.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, Duration.zero, movie: _long),
  );
}
