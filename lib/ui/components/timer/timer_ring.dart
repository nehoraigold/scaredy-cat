import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';
import 'package:scaredy_cat/ui/components/timer/progress_step.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The timer's progress ring around its readout. It fills the square box it
/// is given and scales the ring and the readout box with it, so [child]
/// stays inside the stroke.
class TimerRing extends StatelessWidget {
  const TimerRing({
    required this.progress,
    required this.isImminent,
    required this.semanticsValue,
    required this.child,
    this.stepBack,
    this.stepForward,
    this.marks = const [],
    this.canDrag = false,
    this.isHeld = false,
    this.aboveReadout,
    super.key,
  });

  static const semanticsLabel = 'Movie progress';

  /// From 0 to 1; anything outside is clamped.
  final double progress;

  /// Turns the dot lilac, with the countdown that turns red.
  final bool isImminent;

  /// What screen readers hear after [semanticsLabel].
  final String semanticsValue;

  /// What a screen reader's decrease and increase do. Null when not offered.
  final ProgressStep? stepBack;
  final ProgressStep? stepForward;

  /// The jump scares drawn on the ring. Screen readers hear about them only
  /// through [semanticsValue].
  final List<ScareMark> marks;

  /// Draws the dot as a knob, which looks like something to grab.
  final bool canDrag;

  /// Puts a halo round the knob. It fades in and out, and nothing else on the
  /// ring ever animates.
  final bool isHeld;

  final Widget child;

  /// Sits just over the readout box at its own size, and never moves or
  /// shrinks the readout. Null leaves that space empty.
  final Widget? aboveReadout;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = constraints.biggest.shortestSide;
      final readout =
          AppTimerLayout.timerReadout * (side / AppTimerLayout.timerRing);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: _ring(context)),
          if (aboveReadout case final aboveReadout?)
            Positioned(
              bottom: (side + readout.height) / 2 + AppSpacing.xs,
              child: aboveReadout,
            ),
          SizedBox.fromSize(size: readout, child: child),
        ],
      );
    },
  );

  Widget _ring(BuildContext context) => Semantics(
    label: semanticsLabel,
    value: semanticsValue,
    decreasedValue: stepBack?.value,
    onDecrease: stepBack?.onStep,
    increasedValue: stepForward?.value,
    onIncrease: stepForward?.onStep,
    child: TweenAnimationBuilder(
      tween: Tween<double>(end: isHeld ? 1 : 0),
      duration: AppMotion.duration(context, AppMotion.quick),
      builder: (context, haloOpacity, _) =>
          CustomPaint(painter: _painter(AppLook.of(context), haloOpacity)),
    ),
  );

  TimerRingPainter _painter(AppLook look, double haloOpacity) =>
      TimerRingPainter(
        progress: progress,
        isImminent: isImminent,
        look: look,
        geometry: canDrag ? RingGeometry.timerWithKnob : RingGeometry.timer,
        marks: marks,
        haloOpacity: haloOpacity,
      );
}
