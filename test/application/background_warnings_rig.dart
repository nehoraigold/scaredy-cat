import 'package:scaredy_cat/application/background_warnings.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/movie.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_warning_playback.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/scare_at.dart';

/// [BackgroundWarnings] over a [FakeWarningPlayback], a fake visibility and
/// a fake wall clock that moves with playback.
class BackgroundWarningsRig {
  BackgroundWarningsRig(List<Duration> scareTimes)
    : this.forMovie(movieWithScaresAt('Movie', scareTimes));

  BackgroundWarningsRig.forMovie(Movie movie)
    : playback = FakeWarningPlayback(movie) {
    warnings = BackgroundWarnings(
      playback: playback,
      scheduler: scheduler,
      visibility: visibility,
      now: () => now,
    );
  }

  final FakeWarningPlayback playback;
  final scheduler = RecordingBackgroundWarningScheduler();
  final visibility = FakeAppVisibility();
  DateTime now = DateTime.utc(2026, 12, 26, 20);
  late final BackgroundWarnings warnings;

  /// Moves playback to [elapsed] and, while playing, the wall clock on by as
  /// much.
  void tickAt(Duration elapsed) {
    if (playback.status == PlaybackStatus.playing) {
      now = now.add(elapsed - playback.exactElapsed);
    }
    playback.moveTo(elapsed);
  }

  /// Wall time passes, as while paused, and playback notifies.
  void wait(Duration duration) {
    now = now.add(duration);
    playback.tick();
  }

  /// The wall-clock moments for scares at [scareTimes] from [elapsed].
  List<DateTime> momentsOf(List<Duration> scareTimes, {Duration? from}) {
    final elapsed = from ?? playback.exactElapsed;
    return [for (final time in scareTimes) now.add(time - elapsed)];
  }
}
