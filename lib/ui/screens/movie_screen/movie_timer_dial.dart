import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer ring and its readout, centered in the space between the header
/// and the controls, as large as fits up to [AppSizes.timerRing]. Below
/// [AppSizes.timerRingMin] the ring stops shrinking and the space scrolls,
/// so a tiny screen never overflows.
class MovieTimerDial extends StatelessWidget {
  const MovieTimerDial(this.playback, {super.key});

  final PlaybackController playback;

  static const _padding = EdgeInsets.symmetric(vertical: AppSpacing.md);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fits = min(
        AppSizes.timerRing,
        min(constraints.maxWidth, constraints.maxHeight - _padding.vertical),
      );
      if (fits >= AppSizes.timerRingMin) {
        return Padding(
          padding: _padding,
          child: Center(child: _ring(fits)),
        );
      }
      return SingleChildScrollView(
        padding: _padding,
        child: Center(
          child: _ring(min(AppSizes.timerRingMin, constraints.maxWidth)),
        ),
      );
    },
  );

  Widget _ring(double dimension) {
    final countdown = playback.countdown;
    return SizedBox.square(
      dimension: dimension,
      child: TimerRing(
        progress: playback.progress,
        isImminent: countdown?.isImminent ?? false,
        child: ScareCountdownHero(
          phase: PlaybackPhase.of(playback.status, countdown),
          countdown: countdown,
          elapsed: playback.elapsed,
          scareFilter: playback.scareFilter,
        ),
      ),
    );
  }
}
