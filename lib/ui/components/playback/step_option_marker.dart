import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// Draws [child], a round `StepPicker` option, bigger and ringed while
/// [isMarked], on an opaque circle so nothing behind it shows through. Its
/// layout size never changes.
class StepOptionMarker extends StatelessWidget {
  const StepOptionMarker({
    required this.isMarked,
    required this.child,
    super.key,
  });

  final bool isMarked;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: isMarked ? 1 : 0),
    duration: AppMotion.duration(context, AppMotion.quick),
    curve: AppMotion.standard,
    builder: _grown,
    child: child,
  );

  /// [progress] goes from 0 at rest to 1 when marked.
  Widget _grown(BuildContext context, double progress, Widget? child) {
    final ring = Theme.of(context).colorScheme.secondary;
    return Transform.scale(
      scale: 1 + (AppTimerLayout.skipOptionGrowth - 1) * progress,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppLook.of(context).gradients.sheet.scale(progress),
          border: Border.all(
            color: ring.withValues(alpha: progress),
            width: AppTimerLayout.skipOptionRing,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: child,
      ),
    );
  }
}
