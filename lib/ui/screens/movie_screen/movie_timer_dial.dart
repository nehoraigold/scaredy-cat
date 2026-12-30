import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer ring with the next scare's details under it, centered in the
/// space between the header and the controls. The ring is as large as fits
/// over the details' reserved room, up to [AppSizes.timerRing], so it never
/// moves from one scare to the next. When the ring at its
/// [AppSizes.timerRingMin] or a long description doesn't fit, the ring and
/// the details scroll together.
class MovieTimerDial extends StatelessWidget {
  const MovieTimerDial(this.playback, {required this.visibility, super.key});

  final PlaybackController playback;
  final TimerVisibility visibility;

  static const _padding = EdgeInsets.symmetric(vertical: AppSpacing.md);

  @override
  Widget build(BuildContext context) {
    final reserved = _reservedHeight(MediaQuery.textScalerOf(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        final free = constraints.maxHeight - _padding.vertical - reserved;
        final ring = min(
          constraints.maxWidth,
          free.clamp(AppSizes.timerRingMin, AppSizes.timerRing),
        );
        return SingleChildScrollView(
          padding: _padding,
          child: _ringOverDetails(ring, gapAbove: max(0, (free - ring) / 2)),
        );
      },
    );
  }

  // A finished movie has no next scare to keep room for.
  double _reservedHeight(TextScaler textScaler) =>
      playback.status == PlaybackStatus.finished
      ? 0
      : NextScareDetails.reservedHeight(visibility, textScaler);

  Widget _ringOverDetails(double dimension, {required double gapAbove}) {
    final nextJumpScare = playback.nextJumpScare;
    return Column(
      children: [
        SizedBox(height: gapAbove),
        SizedBox.square(dimension: dimension, child: _ring()),
        if (nextJumpScare != null)
          NextScareDetails(nextJumpScare, visibility: visibility),
      ],
    );
  }

  Widget _ring() {
    final countdown = playback.countdown;
    return TimerRing(
      progress: playback.progress,
      isImminent: countdown?.isImminent ?? false,
      child: ScareCountdownHero(
        phase: PlaybackPhase.of(playback.status, countdown),
        countdown: visibility.showsCountdown ? countdown : null,
        elapsed: playback.elapsed,
        scareFilter: playback.scareFilter,
      ),
    );
  }
}
