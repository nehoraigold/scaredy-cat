import 'package:material_ui/material_ui.dart';

/// Fades out the end of [child] as [progress] goes from 0 to 1, like a mask
/// sliding in from the end: at 1, [child] is hidden for the last [inset] and
/// fades over the [fadeWidth] before that. Its layout never changes.
class EndFadeMask extends StatelessWidget {
  const EndFadeMask({
    required this.progress,
    required this.inset,
    required this.fadeWidth,
    required this.child,
    super.key,
  });

  final Animation<double> progress;
  final double inset;
  final double fadeWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      AnimatedBuilder(animation: progress, builder: _mask, child: child);

  // At rest the child paints exactly as it would with no mask at all.
  Widget _mask(BuildContext context, Widget? child) {
    final value = progress.value;
    if (value == 0) return child!;
    final direction = Directionality.of(context);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => gradientAt(
        width: bounds.width,
        progress: value,
      ).createShader(bounds, textDirection: direction),
      child: child,
    );
  }

  /// Opaque up to `end − progress·(inset + fadeWidth)`, transparent from
  /// `end − progress·inset`, over a box [width] wide.
  LinearGradient gradientAt({required double width, required double progress}) {
    double stop(double fromEnd) =>
        width <= 0 ? 0 : ((width - progress * fromEnd) / width).clamp(0, 1);
    return LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: const [Color(0xFF000000), Color(0x00000000)],
      stops: [stop(inset + fadeWidth), stop(inset)],
    );
  }
}
