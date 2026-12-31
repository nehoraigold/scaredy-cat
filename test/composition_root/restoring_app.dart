import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import 'saved_session_app.dart';

final timer = find.byType(MovieTimerLayout);
final loadingView = find.textContaining(MovieListLoadingView.message);

/// The timer's elapsed line reading [elapsed].
Finder elapsedLine(Duration elapsed) =>
    find.text('${ElapsedLine.label} ${formatDuration(elapsed)}');

/// A scare the app buzzed for, and where playback was then.
typedef Buzz = (Duration scare, Duration at);

/// The real app over fakes, launched with a session an earlier run saved.
/// [sessionMovie] warns at 1:57 and 4:57.
class RestoringApp {
  RestoringApp({List<Movie>? movies, InMemoryPreferenceStore? store})
    : harness = AppHarness(movies ?? [sessionMovie], preferenceStore: store) {
    harness.alert.onWarn = (scare) =>
        buzzes.add((scare.time, harness.clock.elapsed));
  }

  final AppHarness harness;

  /// Every buzz since the first launch, oldest first.
  final buzzes = <Buzz>[];

  RecordingBackgroundWarningScheduler get scheduler =>
      harness.backgroundWarningScheduler;

  PreferenceSavedSessionStore get _store =>
      PreferenceSavedSessionStore(harness.preferenceStore);

  Future<SavedSession?> saved() => _store.read();

  /// Saves a session now, as an earlier run would have: by default
  /// [sessionMovie], playing at 1:00, warned up to the lead time ahead.
  Future<void> save({
    String? movieId,
    Duration position = const Duration(minutes: 1),
    bool isPlaying = true,
    Duration? warnedThrough,
    Set<Duration> byNotification = const {},
  }) => _store.write(
    SavedSession(
      movieId: movieId ?? sessionMovie.id,
      position: position,
      savedAt: harness.wallClock.current,
      isPlaying: isPlaying,
      warned: WarnedScares.restored(
        through: warnedThrough ?? position + seconds(3),
        byNotification: byNotification,
      ),
    ),
  );

  /// Launches the app [away] after now, and pumps the frame a restore that
  /// waits for nothing ends in.
  Future<void> launch(
    WidgetTester tester, {
    Duration away = Duration.zero,
  }) async {
    harness.wallClock.advance(away);
    await harness.pump(tester);
  }

  /// Closes the app and launches it again [away] later.
  Future<void> relaunch(
    WidgetTester tester, {
    Duration away = Duration.zero,
  }) async {
    await harness.unmount(tester);
    await launch(tester, away: away);
  }

  /// Both clocks run on to [end] a second at a time, ticking at each.
  Future<void> playTo(WidgetTester tester, Duration end) async {
    while (harness.clock.elapsed < end) {
      harness.wallClock.advance(seconds(1));
      harness.clock.tickAt(harness.clock.elapsed + seconds(1));
    }
    await tester.pumpAndSettle();
  }
}
