import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback_session.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';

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

  /// Whole seconds, like [elapsed], so the bar moves with the elapsed display.
  double get progress => session.timeline.progressSpan.at(elapsed);

  // Whole seconds, so a button's state matches the time on screen.
  bool get canMoveBack => session.canMoveBack(elapsed);
  bool get canMoveForward => session.canMoveForward(elapsed);
}
