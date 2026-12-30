import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer ring, centered in the space between the header and the controls
/// and as large as fits up to [AppSizes.timerRing], with the next scare's
/// details centered in what's left under it. The details never move or shrink
/// the ring: when they don't fit there, or the ring is at its
/// [AppSizes.timerRingMin], the ring and the details scroll together.
class MovieTimerDial extends StatelessWidget {
  const MovieTimerDial(this.playback, {required this.visibility, super.key});

  final PlaybackController playback;
  final TimerVisibility visibility;

  static const _minGap = AppSpacing.md;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final ring = min(
        constraints.maxWidth,
        (constraints.maxHeight - 2 * _minGap).clamp(
          AppSizes.timerRingMin,
          AppSizes.timerRing,
        ),
      );
      final above = max(_minGap, (constraints.maxHeight - ring) / 2);
      // What's really left, not `above` again: rounding could make the parts
      // add up to a hair more than the height, and then the ring could be
      // dragged although everything fits.
      final below = max(_minGap, constraints.maxHeight - (above + ring));
      return SingleChildScrollView(
        child: _ringOverDetails(ring, above: above, below: below),
      );
    },
  );

  Widget _ringOverDetails(
    double dimension, {
    required double above,
    required double below,
  }) => Column(
    children: [
      SizedBox(height: above),
      SizedBox.square(dimension: dimension, child: _ring()),
      Container(
        constraints: BoxConstraints(minHeight: below),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: _details(),
      ),
    ],
  );

  Widget? _details() {
    final nextJumpScare = playback.nextJumpScare;
    if (nextJumpScare == null) return null;
    return NextScareDetails(nextJumpScare, visibility: visibility);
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
