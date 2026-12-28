import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The timer's progress ring around its readout. It fills the square box it
/// is given and scales the ring and the readout box with it, so [child]
/// stays inside the stroke.
class TimerRing extends StatelessWidget {
  const TimerRing({
    required this.progress,
    required this.isImminent,
    required this.child,
    super.key,
  });

  static const semanticsLabel = 'Movie progress';

  /// From 0 to 1; anything outside is clamped.
  final double progress;

  /// Turns the dot lilac, with the countdown that turns red.
  final bool isImminent;

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = constraints.biggest.shortestSide / AppSizes.timerRing;
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: _ring()),
          SizedBox.fromSize(size: AppSizes.timerReadout * scale, child: child),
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
