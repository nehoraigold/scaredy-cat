import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/application/playback/timer_reading.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/timer/dragged_time_readout.dart';
import 'package:scaredy_cat/ui/components/timer/progress_step.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/playback/movie_progress_value.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/adjust_and_announce.dart';

/// The timer ring for [playback] at [reading], with the next scare's type and
/// the countdown inside it, or the dragged time while [isHeld]. Screen readers
/// can move playback on it by [step].
class MovieTimerRing extends StatelessWidget {
  const MovieTimerRing(
    this.playback, {
    required this.reading,
    required this.visibility,
    required this.isHeld,
    super.key,
  });

  static const step = Duration(minutes: 5);

  final PlaybackController playback;
  final TimerReading reading;
  final TimerVisibility visibility;
  final bool isHeld;

  @override
  Widget build(BuildContext context) => TimerRing(
    progress: reading.progress,
    isImminent: _isImminent,
    semanticsValue: _value(reading.progress, reading.jumpScaresAhead),
    stepBack: _step(context, -step),
    stepForward: _step(context, step),
    marks: visibility.showsScareTimes ? playback.scareMarks : const [],
    canDrag: playback.canMoveOnRing(visibility),
    isHeld: isHeld,
    aboveReadout: _type(),
    child: isHeld ? _draggedTime() : _countdown(),
  );

  // While held, a hidden countdown must not show through the dot's color.
  bool get _isImminent =>
      (reading.countdown?.isImminent ?? false) &&
      (!isHeld || visibility.showsCountdown);

  Widget _countdown() => ScareCountdownHero(
    phase: PlaybackPhase.of(playback.status, reading.countdown),
    countdown: visibility.showsCountdown ? reading.countdown : null,
    elapsed: reading.elapsed,
    scareFilter: playback.scareFilter,
  );

  Widget _draggedTime() => DraggedTimeReadout(
    reading,
    showsNextScare: visibility.showsCountdown,
    scareFilter: playback.scareFilter,
  );

  Widget? _type() {
    final nextJumpScare = reading.nextJumpScare;
    if (!visibility.showsIntensity || nextJumpScare == null) return null;
    return TimerScareType(nextJumpScare.type);
  }

  String _value(double progress, int scaresAhead) => MovieProgressValue.of(
    progress,
    scaresAhead: visibility.showsScareTimes ? scaresAhead : null,
    scareFilter: playback.scareFilter,
  );

  ProgressStep? _step(BuildContext context, Duration offset) {
    final target = playback.ringStep(offset, visibility);
    if (target == null) return null;
    return ProgressStep(
      value: _value(
        playback.progressAt(target),
        playback.jumpScaresAheadAt(target),
      ),
      onStep: () => _stepIfStillOffered(context, offset),
    );
  }

  // The clock has moved on since the step was built, so a swipe could
  // otherwise finish the movie.
  void _stepIfStillOffered(BuildContext context, Duration offset) {
    if (playback.ringStep(offset, visibility) == null) return;
    adjustAndAnnounce(context, playback, offset);
  }
}
