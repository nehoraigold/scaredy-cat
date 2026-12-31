import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_timeline.dart';
import 'package:scaredy_cat/domain/restored_session.dart';

/// One watch of one movie: whether it has started or finished, and how far
/// it has been checked for scares. A new movie gets a new session.
final class PlaybackSession {
  PlaybackSession.of(this.movie)
    : timeline = movie == null ? MovieTimeline.empty : MovieTimeline.of(movie);

  /// Started by an earlier run of the app, and checked up to its position.
  PlaybackSession.restored(RestoredSession session)
    : movie = session.movie,
      timeline = MovieTimeline.of(session.movie),
      _checkedUntil = session.position,
      _hasStarted = true;

  /// Null when no movie has been watched yet, or the session ended.
  final Movie? movie;
  final MovieTimeline timeline;
  Duration _checkedUntil = DueJumpScare.beforeStart;
  bool _hasStarted = false;
  bool _isFinished = false;

  bool get hasStarted => _hasStarted;
  bool get isFinished => _isFinished;
  bool get canStart => movie != null && !_isFinished;

  PlaybackStatus statusWhile({required bool isPlaying}) {
    if (_isFinished) return PlaybackStatus.finished;
    if (!_hasStarted) return PlaybackStatus.notStarted;
    return isPlaying ? PlaybackStatus.playing : PlaybackStatus.paused;
  }

  JumpScare? nextIn(JumpScareSchedule schedule) =>
      schedule.nextAfter(_checkedUntil);

  /// How many scares in [schedule] are left, the one [nextIn] gives included.
  int countAheadIn(JumpScareSchedule schedule) =>
      schedule.countAfter(_checkedUntil);

  bool canMoveBack(Duration elapsed) =>
      _canAdjust && timeline.range.canMoveBack(elapsed);
  bool canMoveForward(Duration elapsed) =>
      _canAdjust && timeline.range.canMoveForward(elapsed);
  bool get _canAdjust => _hasStarted && !_isFinished;

  void markStarted() => _hasStarted = true;

  /// Records [position] as checked. True if its whole second differs from
  /// the last checked one, so the display needs a refresh.
  bool checkUntil(Duration position) {
    final secondChanged = position.inSeconds != _checkedUntil.inSeconds;
    _checkedUntil = position;
    return secondChanged;
  }

  /// Finishes the session once [position] passes the movie's end.
  bool finishIfOver(Duration position) {
    if (timeline.end.hasPassed(position)) _isFinished = true;
    return _isFinished;
  }
}
