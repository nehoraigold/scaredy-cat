import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_end.dart';
import 'package:scaredy_cat/domain/playback_range.dart';
import 'package:scaredy_cat/domain/progress_span.dart';

/// Everything playback derives from one movie's times.
final class MovieTimeline {
  const MovieTimeline({
    required this.schedule,
    required this.end,
    required this.progressSpan,
    required this.range,
  });

  factory MovieTimeline.of(Movie movie) => MovieTimeline(
    schedule: JumpScareSchedule(movie.jumpScares),
    end: MovieEnd(movie),
    progressSpan: ProgressSpan.of(movie),
    range: PlaybackRange.of(movie),
  );

  /// No movie: no scares, no end, nothing to move through.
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
}
