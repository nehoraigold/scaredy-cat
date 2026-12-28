import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_end.dart';

/// How far playback is through the stretch the timer bar covers.
final class ProgressSpan {
  const ProgressSpan({required this.end});

  /// Ends where [MovieEnd] says, so the bar is full on the same tick the movie
  /// finishes and never while scares are still coming.
  factory ProgressSpan.of(Movie movie) =>
      ProgressSpan(end: MovieEnd.timelineEnd(movie));

  static const empty = ProgressSpan(end: Duration.zero);

  final Duration end;

  /// How far [elapsed] is from 0 to [end], clamped to 0..1.
  /// 1.0 when [end] is zero.
  double at(Duration elapsed) {
    final endMicroseconds = end.inMicroseconds;
    if (endMicroseconds <= 0) return 1;
    return (elapsed.inMicroseconds / endMicroseconds).clamp(0, 1).toDouble();
  }
}
