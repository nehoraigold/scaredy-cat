import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/movie_end.dart';

/// Where playback may be moved to: from zero to [end].
final class PlaybackRange {
  const PlaybackRange({required this.end});

  /// From zero to [MovieEnd.timelineEnd].
  factory PlaybackRange.of(Movie movie) =>
      PlaybackRange(end: MovieEnd.timelineEnd(movie));

  static const empty = PlaybackRange(end: Duration.zero);

  final Duration end;

  bool canMoveBack(Duration position) => position > Duration.zero;

  bool canMoveForward(Duration position) => position < end;

  /// [position] moved by [offset], clamped to zero..[end].
  Duration shift(Duration position, Duration offset) =>
      clamp(position + offset);

  /// [position], or the nearer of zero and [end] when it's outside them.
  Duration clamp(Duration position) {
    if (position < Duration.zero) return Duration.zero;
    if (position > end) return end;
    return position;
  }
}
