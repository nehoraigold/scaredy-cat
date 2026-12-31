import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/movie_end.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// A saved session as it continues now, in a movie from the loaded list.
final class RestoredSession {
  const RestoredSession._({
    required this.movie,
    required this.position,
    required this.isPlaying,
    required this.warned,
  });

  final Movie movie;
  final Duration position;
  final bool isPlaying;
  final WarnedScares warned;

  /// [saved] at [now], where no scare it has passed warns. Null once the
  /// session is over.
  static RestoredSession? of(
    SavedSession saved,
    Movie movie, {
    required DateTime now,
  }) {
    final position = saved.positionAt(now);
    if (_isOver(movie, position, isPlaying: saved.isPlaying)) return null;
    return RestoredSession._(
      movie: movie,
      position: position,
      isPlaying: saved.isPlaying,
      warned: saved.warned.movedForwardTo(position),
    );
  }

  // A playing movie with no runtime is over at its last scare, or it would
  // come back days later. A paused one waits for the viewer.
  static bool _isOver(
    Movie movie,
    Duration position, {
    required bool isPlaying,
  }) => isPlaying
      ? position >= MovieEnd.timelineEnd(movie)
      : MovieEnd(movie).hasPassed(position);

  /// The same session once its pending notifications are cancelled, of which
  /// [undelivered] never fired (null when that isn't known).
  RestoredSession takingBack(int? undelivered, {required Duration lead}) =>
      RestoredSession._(
        movie: movie,
        position: position,
        isPlaying: isPlaying,
        warned: warned.takenBack(undelivered, position: position, lead: lead),
      );
}
