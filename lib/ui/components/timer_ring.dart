import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer's progress ring around its readout. It fills the square box it
/// is given and scales the ring and the readout box with it, so [child]
/// stays inside the stroke.
class TimerRing extends StatelessWidget {
  const TimerRing({
    required this.progress,
    required this.isImminent,
    required this.child,
    this.aboveReadout,
    super.key,
  });

  static const semanticsLabel = 'Movie progress';

  /// From 0 to 1; anything outside is clamped.
  final double progress;

  /// Turns the dot lilac, with the countdown that turns red.
  final bool isImminent;

  final Widget child;

  /// Sits just over the readout box at its own size, and never moves or
  /// shrinks the readout. Null leaves that space empty.
  final Widget? aboveReadout;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = constraints.biggest.shortestSide;
      final readout = AppSizes.timerReadout * (side / AppSizes.timerRing);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: _ring()),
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

  /// Screen readers hear the same percent the old progress bar gave them.
  Widget _ring() => Semantics(
    label: semanticsLabel,
    value: '${(progress.clamp(0, 1) * 100).round()}%',
    child: CustomPaint(
      painter: TimerRingPainter(progress: progress, isImminent: isImminent),
    ),
  );
}
