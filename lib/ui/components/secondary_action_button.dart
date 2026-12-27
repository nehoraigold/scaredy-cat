import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// A full-width capsule action that sits below the primary one, such as
/// Stop and watch this one: a faint lilac fill with a thin lilac edge.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label.
class SecondaryActionButton extends StatelessWidget {
  const SecondaryActionButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  /// Only Ready's Test vibration uses one, until its redesign (#203).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = _style(Theme.of(context));
    final text = Text(label, textAlign: TextAlign.center);
    final iconData = icon;
    if (iconData == null) {
      return OutlinedButton(onPressed: onPressed, style: style, child: text);
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(iconData),
      label: text,
    );
  }

  ButtonStyle _style(ThemeData theme) => OutlinedButton.styleFrom(
    backgroundColor: AppSurfaceColors.secondaryFill,
    foregroundColor: theme.colorScheme.onSurface,
    side: const BorderSide(color: AppSurfaceColors.secondaryEdge),
    minimumSize: const Size.fromHeight(AppSizes.actionButton),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.capsule),
    ),
    textStyle: AppContentTypography.buttonLabel(theme),
  );
}
