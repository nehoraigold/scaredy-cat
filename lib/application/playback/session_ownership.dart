import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

/// How one movie relates to the single playback session, derived in one
/// place so a Movie screen's layout and its Watch Movie action agree.
enum SessionOwnership {
  /// The session is this movie's and has started: its screen shows the timer.
  own,

  /// Nothing is playing or paused: Watch Movie goes straight to Ready.
  free,

  /// Another movie is playing or paused: Watch Movie asks first.
  taken;

  /// Compares by identity, like `MovieSelection.select`.
  static SessionOwnership of(
    Movie movie, {
    required Movie? selected,
    required PlaybackStatus status,
  }) {
    if (identical(movie, selected) && status != PlaybackStatus.notStarted) {
      return own;
    }
    return switch (status) {
      PlaybackStatus.playing || PlaybackStatus.paused => taken,
      PlaybackStatus.notStarted || PlaybackStatus.finished => free,
    };
  }
}
