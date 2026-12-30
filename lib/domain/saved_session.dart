import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie_start.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// A running session as it was at [savedAt].
final class SavedSession {
  const SavedSession({
    required this.movieId,
    required this.position,
    required this.savedAt,
    required this.isPlaying,
    required this.warned,
  });

  final String movieId;
  final Duration position;
  final DateTime savedAt;
  final bool isPlaying;
  final WarnedScares warned;

  /// Whether restoring [other] would bring back the same session, when the
  /// scares of [schedule] warn.
  bool restoresSameAs(SavedSession other, JumpScareSchedule schedule) =>
      other.movieId == movieId &&
      other.isPlaying == isPlaying &&
      _isAtSamePlaceAs(other) &&
      warned.leavesSameScaresAs(other.warned, schedule);

  bool _isAtSamePlaceAs(SavedSession other) => isPlaying
      ? MovieStart.isSame(_movieStart, other._movieStart)
      : other.position == position;

  DateTime get _movieStart => MovieStart.of(position, now: savedAt);
}
