import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_capsule_button.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The glass "End" capsule in the timer's header. Screen readers hear
/// "End movie", which contains the visible label for voice control.
class EndMovieButton extends StatelessWidget {
  const EndMovieButton({required this.onPressed, super.key});

  static const label = 'End';
  static const semanticsLabel = 'End movie';

  final VoidCallback onPressed;

  // A capsule fills the width it's given, so this one sizes to its label
  // instead of taking the title's room.
  @override
  Widget build(BuildContext context) => IntrinsicWidth(
    child: GlassCapsuleButton(
      label: label,
      semanticsLabel: semanticsLabel,
      onPressed: onPressed,
      constraints: const BoxConstraints(
        minWidth: AppSizes.backButton,
        minHeight: AppSizes.backButton,
        maxWidth: AppSizes.endButtonMaxWidth,
      ),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    ),
  );
}
