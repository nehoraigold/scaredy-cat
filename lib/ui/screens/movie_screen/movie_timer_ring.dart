import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/progress_step.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/movie_progress_value.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/adjust_and_announce.dart';

/// The timer ring for [playback], with the next scare's type and the
/// countdown inside it. Screen readers can move playback on it by [step].
class MovieTimerRing extends StatelessWidget {
  const MovieTimerRing(this.playback, {required this.visibility, super.key});

  static const step = Duration(minutes: 5);

  final PlaybackController playback;
  final TimerVisibility visibility;

  @override
  Widget build(BuildContext context) {
    final countdown = playback.countdown;
    return TimerRing(
      progress: playback.progress,
      isImminent: countdown?.isImminent ?? false,
      semanticsValue: _value(playback.progress, playback.jumpScaresAhead),
      stepBack: _step(context, -step),
      stepForward: _step(context, step),
      marks: visibility.showsScareTimes ? playback.scareMarks : const [],
      aboveReadout: _type(),
      child: ScareCountdownHero(
        phase: PlaybackPhase.of(playback.status, countdown),
        countdown: visibility.showsCountdown ? countdown : null,
        elapsed: playback.elapsed,
        scareFilter: playback.scareFilter,
      ),
    );
  }

  Widget? _type() {
    final nextJumpScare = playback.nextJumpScare;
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
