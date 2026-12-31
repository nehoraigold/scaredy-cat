import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/button_label.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_button_style.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// The one full-width call to action on a screen, such as Start: a raised
/// violet capsule with an optional [glyph] before the label.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label.
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    required this.label,
    required this.onPressed,
    this.glyph,
    super.key,
  });

  static final BorderRadius borderRadius = BorderRadius.circular(
    AppRadius.capsule,
  );

  final String label;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;
  final AppGlyph? glyph;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onPressed,
      style: _style(Theme.of(context)),
      clipBehavior: PressedButtonStyle.clipBehavior,
      child: ButtonLabel(
        label: label,
        glyph: glyph,
        glyphSize: AppSizes.buttonIcon,
      ),
    );
    if (onPressed == null) return button;
    return RaisedSurface(
      gradient: AppGradients.primaryButton,
      depth: AppElevation.button,
      borderRadius: borderRadius,
      child: button,
    );
  }

  // Only the enabled fill is set, so a disabled button keeps the plain
  // Material disabled look.
  ButtonStyle _style(ThemeData theme) => PressedButtonStyle.fill(
    color: AppSurfaceColors.primaryPressed,
    borderRadius: borderRadius,
  ).merge(_ownStyle(theme));

  ButtonStyle _ownStyle(ThemeData theme) => FilledButton.styleFrom(
    backgroundColor: AppSurfaceColors.raisedButtonFill,
    foregroundColor: theme.colorScheme.onPrimary,
    minimumSize: const Size.fromHeight(AppSizes.actionButton),
    shape: RoundedRectangleBorder(borderRadius: borderRadius),
    textStyle: AppContentTypography.buttonLabel(theme),
  );
}
