import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/warnings/preferred_scare_warnings.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/skipped_warning_check_builder.dart';

/// A [PlaybackController] wired to fakes, counting its notifications. The
/// lead time is zero unless a test sets [leadTime], so warnings come at the
/// scare as before #72.
class PlaybackRig {
  PlaybackRig([Movie? movie]) : selection = ValueNotifier(movie) {
    controller = PlaybackController(
      selection: selection,
      clock: clock,
      warnings: PreferredScareWarnings(
        alert: alert,
        leadTime: leadTime,
        scareFilter: scareFilter,
        skippedWarnings: buildSkippedWarningCheck(),
      ),
    )..addListener(() => notifications++);
  }

  final ValueNotifier<Movie?> selection;
  final leadTime = ValueNotifier(Duration.zero);
  final scareFilter = ValueNotifier(ScareFilter.all);
  final clock = FakePlaybackClock();
  final alert = RecordingJumpScareAlert();
  late final PlaybackController controller;
  int notifications = 0;

  /// Starts playback and ticks once at each of [times].
  void playThrough(List<Duration> times) {
    controller.start();
    times.forEach(clock.tickAt);
  }

  List<Duration> get warnedTimes =>
      alert.warned.map((scare) => scare.time).toList();
}
