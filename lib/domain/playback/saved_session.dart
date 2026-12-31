import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/playback/movie_start.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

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

  /// Where the movie is at [now]. A playing one has moved on since [savedAt],
  /// but never back, whatever the phone's clock says.
  Duration positionAt(DateTime now) => isPlaying && now.isAfter(savedAt)
      ? position + now.difference(savedAt)
      : position;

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
