import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_session.dart';
import 'package:scaredy_cat/application/playback/timer_reading.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/playback/playback_drag.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';

/// What the screens show of the running session.
mixin PlaybackReadout {
  @protected
  PlaybackSession get session;
  Duration get exactElapsed;
  JumpScareSchedule get warningSchedule;

  /// Whole seconds, for display. Timing uses [exactElapsed].
  Duration get elapsed => Duration(seconds: exactElapsed.inSeconds);
  bool get hasStarted => session.hasStarted;

  JumpScare? get nextJumpScare => session.nextIn(warningSchedule);
  ScareCountdown? get countdown =>
      _countdownTo(nextJumpScare, from: exactElapsed);

  /// 0 exactly when [nextJumpScare] is null.
  int get jumpScaresAhead => session.countAheadIn(warningSchedule);

  /// What [jumpScaresAhead] would be with playback at [position].
  int jumpScaresAheadAt(Duration position) =>
      warningSchedule.countAfter(position);

  /// Every scare that warns, passed ones too, on the span [progress] covers.
  List<ScareMark> get scareMarks =>
      session.timeline.progressSpan.marksOf(warningSchedule);

  /// Whole seconds, like [elapsed], so the bar moves with the elapsed display.
  double get progress => progressAt(elapsed);

  /// What [progress] would be with playback at [position].
  double progressAt(Duration position) =>
      session.timeline.progressSpan.at(position);

  // Whole seconds, so a button's state matches the time on screen.
  bool get canMoveBack => session.canMoveBack(elapsed);
  bool get canMoveForward => session.canMoveForward(elapsed);

  TimerReading get reading => TimerReading(
    elapsed: elapsed,
    progress: progress,
    nextJumpScare: nextJumpScare,
    countdown: countdown,
    jumpScaresAhead: jumpScaresAhead,
    isMovieOver: session.timeline.end.hasPassed(exactElapsed),
  );

  /// What [reading] would be if [drag] were released now. Until it moves,
  /// that's where the clock has run to, but never past the end.
  TimerReading readingWhile(PlaybackDrag drag) => _readingAt(
    drag.hasMoved ? drag.position : session.timeline.end.limit(exactElapsed),
  );

  TimerReading _readingAt(Duration position) {
    final elapsed = Duration(seconds: position.inSeconds);
    final next = warningSchedule.nextAfter(position);
    return TimerReading(
      elapsed: elapsed,
      progress: progressAt(elapsed),
      nextJumpScare: next,
      countdown: _countdownTo(next, from: position),
      jumpScaresAhead: jumpScaresAheadAt(position),
      isMovieOver: session.timeline.end.hasPassed(position),
    );
  }

  static ScareCountdown? _countdownTo(
    JumpScare? next, {
    required Duration from,
  }) => next == null ? null : ScareCountdown.until(next.time, elapsed: from);

  /// Whether the viewer may move playback on the ring, which shows where the
  /// ring ends.
  bool canMoveOnRing(TimerVisibility visibility) =>
      session.canAdjust && visibility.showsRingEnd(session.timeline.end);

  /// Where a step of [offset] on the ring lands, or null when it isn't
  /// offered. Whole seconds, like [canMoveBack].
  Duration? ringStep(Duration offset, TimerVisibility visibility) =>
      canMoveOnRing(visibility)
      ? session.timeline.stepFrom(elapsed, offset)
      : null;
}
