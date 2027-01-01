import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// One option of a `ChoiceSelector`: its label, centered, over the
/// selector's pill when selected. Screen readers hear it as one radio
/// button. It grows taller with large text, wrapping its label.
class ChoiceSelectorOption extends StatelessWidget {
  const ChoiceSelectorOption({
    required this.label,
    required this.labelScaler,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String label;

  /// Chosen by the selector so that no word of the label breaks.
  final TextScaler labelScaler;
  final bool isSelected;
  final VoidCallback onTap;

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    inMutuallyExclusiveGroup: true,
    checked: isSelected,
    button: true,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: SilentTapTarget(
      onTap: onTap,
      borderRadius: _capsule,
      builder: (context, isPressed) => PressedFill(
        isPressed: isPressed,
        color: AppLook.of(context).surface.rowPressed,
        borderRadius: _capsule,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.selectorOption),
          child: Center(child: _label(context)),
        ),
      ),
    ),
  );

  Widget _label(BuildContext context) {
    final look = AppLook.of(context);
    // Keyed so that a new look shows at once instead of fading in.
    return TweenAnimationBuilder<Color?>(
      key: ObjectKey(look),
      tween: ColorTween(
        end: isSelected
            ? look.colorScheme.onPrimary
            : look.surface.selectorLabel,
      ),
      duration: AppMotion.duration(context, AppMotion.quick),
      curve: AppMotion.standard,
      builder: (_, color, _) => Text(
        label,
        textAlign: TextAlign.center,
        textScaler: labelScaler,
        style: AppContentTypography.selectorLabel.copyWith(color: color),
      ),
    );
  }
}
