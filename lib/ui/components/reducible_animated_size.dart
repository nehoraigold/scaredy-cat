import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Slides to its [child]'s new size over [duration], or cuts to it in one
/// frame when motion is reduced.
class ReducibleAnimatedSize extends StatelessWidget {
  const ReducibleAnimatedSize({
    required this.duration,
    required this.alignment,
    required this.child,
    this.curve = AppMotion.standard,
    this.clipBehavior = Clip.hardEdge,
    super.key,
  });

  /// An [AppMotion] token, never [Duration.zero].
  final Duration duration;
  final AlignmentGeometry alignment;
  final Curve curve;
  final Clip clipBehavior;
  final Widget child;

  // AnimatedSize asserts with a zero duration, so reduced motion skips it.
  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReduced(context)) return child;
    return AnimatedSize(
      duration: duration,
      curve: curve,
      alignment: alignment,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}
