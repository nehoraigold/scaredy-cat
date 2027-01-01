import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';

final _scares = [seconds(60), seconds(120)];

/// 3:00 long, with scares at 1:00 and 2:00 that warn 3 s before.
final withRuntime = movieWithScaresAt('R', _scares, runtime: seconds(180));

/// The same scares in a movie that doesn't say how long it is.
final noRuntime = movieWithScaresAt('N', _scares);

/// 0:00 is both its start and its end, so neither arrow can move.
final _nowhereToGo = movieWithScaresAt('Opening', [Duration.zero]);

/// Each way a tap on an arrow is disabled, as `(name, position, movie,
/// arrows)`.
final disabledArrows = [
  ('back at 0:00', Duration.zero, withRuntime, [skipBack]),
  ('back at 0.6 s', const Duration(milliseconds: 600), withRuntime, [skipBack]),
  ('forward at the last scare', seconds(120), noRuntime, [skipForward]),
  ('both arrows', Duration.zero, _nowhereToGo, [skipBack, skipForward]),
];

/// Starts [movie]'s timer and moves it straight to [position], so a scare
/// long before it never warned.
Future<AppHarness> startSkippingAt(
  WidgetTester tester,
  Duration position, {
  Movie? movie,
  bool isPaused = false,
}) async {
  final app = await startWatching(tester, movie ?? withRuntime);
  await tickTo(tester, app, position);
  if (isPaused) await tapPlaybackControl(tester);
  app.tapFeedback.reset();
  return app;
}

/// The times of the scares warned about so far.
List<Duration> warnings(AppHarness app) => [
  for (final scare in app.alert.warned) scare.time,
];

/// Plays on second by second to [second].
Future<void> playOn(WidgetTester tester, AppHarness app, int second) async {
  expect(app.clock.isRunning, isTrue);
  while (app.clock.elapsed < seconds(second)) {
    app.clock.tickAt(app.clock.elapsed + seconds(1));
    await tester.pump();
  }
}

Finder elapsedLine(String time) => find.text('${ElapsedLine.label} $time');
