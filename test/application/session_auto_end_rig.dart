import 'package:flutter/animation.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/preferred_scare_warnings.dart';
import 'package:scaredy_cat/application/session_auto_end.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';

import '../fakes/fake_one_shot_timer.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_jump_scare_alert.dart';

/// [SessionAutoEnd] over a real [MovieSelection] and [PlaybackController]
/// with a fake clock and a fake timer.
class SessionAutoEndRig {
  SessionAutoEndRig(Movie movie) {
    selection.select(movie);
    playback = PlaybackController(
      selection: selection,
      clock: clock,
      warnings: PreferredScareWarnings(
        alert: RecordingJumpScareAlert(),
        leadTime: const AlwaysStoppedAnimation(Duration.zero),
        scareFilter: const AlwaysStoppedAnimation(ScareFilter.all),
      ),
    );
    autoEnd = SessionAutoEnd(
      playback: playback,
      selection: selection,
      timer: timer,
    );
  }

  final selection = MovieSelection();
  final clock = FakePlaybackClock();
  final timer = FakeOneShotTimer();
  late final PlaybackController playback;
  late final SessionAutoEnd autoEnd;

  /// Starts playback and ticks once at each of [times].
  void playThrough(List<Duration> times) {
    playback.start();
    times.forEach(clock.tickAt);
  }
}
