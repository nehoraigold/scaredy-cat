import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/long_movies.dart';
import '../fakes/recording_tap_feedback.dart';
import '../fakes/scare_at.dart';
import 'playback_rig.dart';

/// A [PlaybackDragController] over a [PlaybackRig] with a 3 s lead. It plays
/// `longMovie` unless a test picks another movie, or null for none.
class PlaybackDragRig {
  PlaybackDragRig() : this.of(longMovie);

  PlaybackDragRig.of(Movie? movie) : rig = PlaybackRig(movie) {
    rig.leadTime.value = seconds(3);
    drags = PlaybackDragController(
      playback: playback,
      feedback: feedback,
      appUse: appUse,
    )..addListener(() => notifications++);
  }

  final PlaybackRig rig;
  final feedback = RecordingTapFeedback();
  final appUse = FakeAppUse();
  late final PlaybackDragController drags;
  int notifications = 0;

  PlaybackController get playback => rig.controller;
  FakePlaybackClock get clock => rig.clock;
  List<Duration> get warnedTimes => rig.warnedTimes;

  /// Plays, or continues, to [position].
  void playTo(Duration position) => rig.playThrough([position]);

  void playThenPauseAt(Duration position) {
    playTo(position);
    playback.pause();
  }

  /// Grabs at [grabbedAt] and keeps still while the clock runs to [runTo].
  void holdFrom(Duration grabbedAt, {required Duration runTo}) {
    playTo(grabbedAt);
    drags.grab();
    clock.tickAt(runTo);
  }

  /// Grabs at the current position and releases at [target], which must be
  /// inside `longMovie`.
  void dragTo(Duration target) {
    drags
      ..grab()
      ..turnBy((target - playback.elapsed).inSeconds / minutes(100).inSeconds)
      ..release();
  }
}

/// Both ways to let go without having moved.
final letGoInPlace = <String, void Function(PlaybackDragController)>{
  'a release without a move': (drags) => drags.release(),
  'a cancel': (drags) => drags.cancel(),
};
