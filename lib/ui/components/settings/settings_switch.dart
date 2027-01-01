import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The on/off control drawn in a Settings row: a capsule track with a thumb
/// at its end when on and at its start when off. It takes no taps itself,
/// so the row around it stays the only tap target.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({required this.value, super.key});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final duration = AppMotion.duration(context, AppMotion.quick);
    return Semantics(
      toggled: value,
      // Keyed so that a new look shows at once instead of fading in.
      child: AnimatedContainer(
        key: ObjectKey(AppLook.of(context)),
        duration: duration,
        curve: AppMotion.standard,
        width: AppSizes.switchTrack.width,
        height: AppSizes.switchTrack.height,
        padding: const EdgeInsets.all(AppSpacing.switchPadding),
        decoration: _shape(fill: value ? colors.primary : colors.outline),
        foregroundDecoration: _shape(
          edge: value ? colors.primary : colors.onSurfaceVariant,
        ),
        child: AnimatedAlign(
          duration: duration,
          curve: AppMotion.standard,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: _thumb(colors),
        ),
      ),
    );
  }

  // The edge is a foreground decoration because a Container insets its child
  // by its decoration's border, which would shrink the thumb's room; the
  // mockup's inset shadow takes no space.
  static BoxDecoration _shape({Color? fill, Color? edge}) => BoxDecoration(
    color: fill,
    border: edge == null
        ? null
        : Border.all(color: edge, width: AppSizes.switchEdge),
    borderRadius: BorderRadius.circular(AppRadius.capsule),
  );

  Widget _thumb(ColorScheme colors) => Container(
    width: AppSizes.switchThumb.width,
    height: AppSizes.switchThumb.height,
    decoration: BoxDecoration(
      color: colors.onSurface,
      borderRadius: BorderRadius.circular(AppRadius.capsule),
    ),
  );
}
