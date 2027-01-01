import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/button_label.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_button_style.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// A full-width capsule action that sits below the primary one or in a
/// status card, such as Stop and watch this one or Test warnings: a faint
/// lilac fill with a thin lilac edge, and an optional [glyph] before the
/// label.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label.
class SecondaryActionButton extends StatelessWidget {
  const SecondaryActionButton({
    required this.label,
    required this.onPressed,
    this.glyph,
    this.size = SecondaryActionSize.regular,
    super.key,
  });

  final String label;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;
  final AppGlyph? glyph;
  final SecondaryActionSize size;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: _style(context),
    clipBehavior: PressedButtonStyle.clipBehavior,
    child: ButtonLabel(
      label: label,
      glyph: glyph,
      glyphSize: AppSizes.secondaryButtonIcon,
    ),
  );

  static final BorderRadius _borderRadius = BorderRadius.circular(
    AppRadius.capsule,
  );

  ButtonStyle _style(BuildContext context) {
    final surface = AppLook.of(context).surface;
    return PressedButtonStyle.fill(
      color: surface.secondaryPressed,
      borderRadius: _borderRadius,
    ).merge(_ownStyle(Theme.of(context), surface));
  }

  ButtonStyle _ownStyle(ThemeData theme, AppSurfaceColors surface) =>
      OutlinedButton.styleFrom(
        backgroundColor: surface.secondaryFill,
        foregroundColor: theme.colorScheme.onSurface,
        side: BorderSide(color: surface.secondaryEdge),
        minimumSize: Size.fromHeight(size.minHeight),
        shape: RoundedRectangleBorder(borderRadius: _borderRadius),
        textStyle: AppContentTypography.buttonLabel(theme, size.labelStyle),
      );
}
