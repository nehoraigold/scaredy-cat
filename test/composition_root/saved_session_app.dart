import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';

import '../fakes/scare_at.dart';
import '../fakes/watched_key_preference_store.dart';
import '../ui/app_harness.dart';
import '../ui/components/adjust_time_row_finders.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';

const firstScare = Duration(minutes: 2);
const secondScare = Duration(minutes: 5);

/// With the standard 3 s lead it warns at 1:57 and 4:57.
final sessionMovie = movieWithScaresAt('Movie M', [
  firstScare,
  secondScare,
], runtime: const Duration(minutes: 10));

/// The real app over fakes, with what it saves about the running session.
class SavedSessionApp {
  SavedSessionApp([List<Movie>? movies]) {
    harness = AppHarness(movies ?? [sessionMovie], preferenceStore: store);
  }

  /// The app with [movie] started at 0:00.
  static Future<SavedSessionApp> watching(
    WidgetTester tester, {
    Movie? movie,
    List<Movie>? others,
  }) async {
    final watched = movie ?? sessionMovie;
    final app = SavedSessionApp([watched, ...?others]);
    await app.watch(tester, watched);
    return app;
  }

  final store = WatchedKeyPreferenceStore(PreferenceSavedSessionStore.key);
  late final AppHarness harness;

  /// Launches the app and starts [movie].
  Future<void> watch(WidgetTester tester, Movie movie) async {
    await harness.pump(tester);
    await harness.openMovie(tester, movie.title);
    await watchMovie(tester);
  }

  DateTime get now => harness.wallClock.current;

  Future<SavedSession?> saved() => PreferenceSavedSessionStore(store).read();

  /// The time of the next scare a restored session would warn about.
  Future<Duration?> nextUnwarned() async {
    final through = (await saved())!.warned.through;
    return JumpScareSchedule(sessionMovie.jumpScares).nextAfter(through)?.time;
  }

  /// Both clocks run on to [elapsed], then playback ticks. Moving only one
  /// would look like the viewer moving the timer.
  Future<void> playTo(WidgetTester tester, Duration elapsed) {
    harness.wallClock.advance(elapsed - harness.clock.elapsed);
    return tickTo(tester, harness, elapsed);
  }

  Future<void> tapPlayPause(WidgetTester tester) => tapPlaybackControl(tester);

  /// Taps the adjust-time button showing [label], such as `+15 s`.
  Future<void> adjust(WidgetTester tester, String label) async {
    await tester.tap(adjustButton(label));
    await tester.pumpAndSettle();
  }
}
