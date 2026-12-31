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

  // At rest the fill is the same color fully transparent, so the fade never
  // passes through black.
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: AppMotion.duration(context, AppMotion.quick),
    curve: AppMotion.standard,
    decoration: BoxDecoration(
      color: isPressed ? color : color.withValues(alpha: 0),
      borderRadius: borderRadius,
      shape: shape,
    ),
    child: child,
  );
}
