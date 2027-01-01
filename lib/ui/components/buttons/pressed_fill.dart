import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Paints [color] behind [child] while [isPressed], fading in and out over
/// [AppMotion.quick]. The one place a pressed state is drawn, so every press
/// fades alike and is a cut under reduce motion.
class PressedFill extends StatelessWidget {
  const PressedFill({
    required this.isPressed,
    required this.color,
    required this.child,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  final bool isPressed;
  final Color color;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final Widget child;

  // Animates how pressed it is rather than the color, so a new look shows at
  // once. At rest the fill is the same color fully transparent, so the fade
  // never passes through black.
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: isPressed ? 1 : 0),
    duration: AppMotion.duration(context, AppMotion.quick),
    curve: AppMotion.standard,
    builder: (_, pressed, child) => DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: color.a * pressed),
        borderRadius: borderRadius,
        shape: shape,
      ),
      child: child,
    ),
    child: child,
  );
}
