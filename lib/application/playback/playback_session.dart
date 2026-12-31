import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/movie_timeline.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';
import 'package:scaredy_cat/domain/warnings/due_jump_scare.dart';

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
  bool _isHeld = false;

  bool get hasStarted => _hasStarted;
  bool get isFinished => _isFinished;

  /// Whether the viewer is picking a new time, so nothing may finish it.
  bool get isHeld => _isHeld;
  bool get canStart => movie != null && !_isFinished && !_isHeld;

  /// Whether the time may be changed at all. A hold doesn't change this.
  bool get canAdjust => _hasStarted && !_isFinished;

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
      canAdjust && timeline.range.canMoveBack(elapsed);
  bool canMoveForward(Duration elapsed) =>
      canAdjust && timeline.range.canMoveForward(elapsed);

  void markStarted() => _hasStarted = true;

  /// Returns whether it's held: only while [canAdjust].
  bool hold() => _isHeld = canAdjust;

  void letGo() => _isHeld = false;

  /// Records [position] as checked. True if its whole second differs from
  /// the last checked one, so the display needs a refresh.
  bool checkUntil(Duration position) {
    final secondChanged = position.inSeconds != _checkedUntil.inSeconds;
    _checkedUntil = position;
    return secondChanged;
  }

  /// Finishes the session once [position] passes the movie's end, unless it's
  /// held.
  bool finishIfOver(Duration position) {
    if (!_isHeld && timeline.end.hasPassed(position)) _isFinished = true;
    return _isFinished;
  }
}
