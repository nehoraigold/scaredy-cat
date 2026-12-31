import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/movie_end.dart';
import 'package:scaredy_cat/domain/playback/playback_range.dart';
import 'package:scaredy_cat/domain/playback/progress_span.dart';

/// Everything playback derives from one movie.
final class MovieTimeline {
  const MovieTimeline({
    required this.schedule,
    required this.end,
    required this.progressSpan,
    required this.range,
  });

  MovieTimeline.of(Movie movie)
    : schedule = JumpScareSchedule(movie.jumpScares),
      end = MovieEnd(movie),
      progressSpan = ProgressSpan.of(movie),
      range = PlaybackRange.of(movie);

  /// No movie: nothing alerts, nothing finishes and nothing can be moved.
  static final empty = MovieTimeline(
    schedule: JumpScareSchedule.empty,
    end: MovieEnd.unknown,
    progressSpan: ProgressSpan.empty,
    range: PlaybackRange.empty,
  );

  final JumpScareSchedule schedule;
  final MovieEnd end;
  final ProgressSpan progressSpan;
  final PlaybackRange range;

  /// Where a step of [offset] from [position] lands. Null at a stop, and when
  /// the step would finish the movie.
  Duration? stepFrom(Duration position, Duration offset) {
    final canMove = offset.isNegative
        ? range.canMoveBack(position)
        : range.canMoveForward(position);
    if (!canMove) return null;
    final target = range.shift(position, offset);
    return end.hasPassed(target) ? null : target;
  }
}
