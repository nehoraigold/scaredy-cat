import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback_session.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/domain/scare_mark.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';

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
  ScareCountdown? get countdown => switch (nextJumpScare) {
    final next? => ScareCountdown.until(next.time, elapsed: exactElapsed),
    null => null,
  };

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
