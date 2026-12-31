import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

/// When playback of a movie is over.
final class MovieEnd {
  /// The runtime, but never before the last jump scare, so a runtime that is
  /// too short in the data still lets every scare alert.
  MovieEnd(Movie movie) : time = _endOf(movie);

  const MovieEnd._(this.time);

  static const unknown = MovieEnd._(null);

  /// Null when the runtime is unknown: the movie never finishes on its own.
  final Duration? time;

  bool hasPassed(Duration elapsed) {
    final time = this.time;
    return time != null && elapsed >= time;
  }

  /// [elapsed], but never past the end. Unchanged when the end is unknown.
  Duration limit(Duration elapsed) {
    final time = this.time;
    return time != null && elapsed > time ? time : elapsed;
  }

  /// The furthest point the timer can reach: the movie's end when known,
  /// otherwise the last jump scare.
  static Duration timelineEnd(Movie movie) =>
      MovieEnd(movie).time ?? JumpScareSchedule(movie.jumpScares).end;

  static Duration? _endOf(Movie movie) {
    final runtime = movie.runtime;
    if (runtime == null) return null;
    final lastScare = JumpScareSchedule(movie.jumpScares).end;
    return runtime < lastScare ? lastScare : runtime;
  }
}
