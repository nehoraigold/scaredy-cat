import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/fade_progress.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// A pushed screen's own transition: it fades in while sliding
/// [AppMotion.slideOffset] from the end edge, and leaves the same way back.
class ScreenSlideTransition extends StatelessWidget {
  const ScreenSlideTransition({
    required this.animation,
    required this.isTracking,
    required this.child,
    super.key,
  });

  /// The route's linear animation, 0 hidden to 1 at rest. Running in reverse
  /// means leaving.
  final Animation<double> animation;

  /// A back swipe drives [animation], so the screen follows the finger
  /// linearly instead of easing.
  final bool isTracking;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isLeaving = animation.status == AnimationStatus.reverse;
    final opacity = isTracking
        ? animation.value
        : FadeProgress.opacity(animation.value, isLeaving: isLeaving);
    return Transform.translate(
      offset: Offset(_offset(context, opacity), 0),
      child: Opacity(
        opacity: opacity,
        alwaysIncludeSemantics: true,
        child: child,
      ),
    );
  }

  static double _offset(BuildContext context, double opacity) {
    final towardEnd = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return towardEnd * (1 - opacity) * AppMotion.slideOffset;
  }
}
