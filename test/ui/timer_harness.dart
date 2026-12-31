import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import 'app_harness.dart';
import 'watch_movie.dart';

/// Opens [movie] in a fresh app, starts the timer, and returns the harness
/// with its tap count back at zero, so tests count only timer-control taps.
Future<AppHarness> startWatching(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await watchMovie(tester);
  app.tapFeedback.reset();
  return app;
}

/// Moves the timer to [elapsed] (time only moves while playing) and settles.
Future<void> tickTo(
  WidgetTester tester,
  AppHarness app,
  Duration elapsed,
) async {
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

/// Taps the round play/pause control, whichever it shows, and settles.
Future<void> tapPlaybackControl(WidgetTester tester) async {
  await tester.tap(find.byType(PlaybackControl));
  await tester.pumpAndSettle();
}
