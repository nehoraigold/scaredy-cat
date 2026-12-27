import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The one full-width call to action on a screen, such as Start.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label.
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = _style(Theme.of(context));
    final text = Text(label, textAlign: TextAlign.center);
    final iconData = icon;
    if (iconData == null) {
      return FilledButton(onPressed: onPressed, style: style, child: text);
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(iconData),
      label: text,
    );
  }

  static final _radius = BorderRadius.circular(AppRadius.button);

  ButtonStyle _style(ThemeData theme) => FilledButton.styleFrom(
    backgroundColor: theme.colorScheme.primary,
    foregroundColor: theme.colorScheme.onPrimary,
    minimumSize: const Size.fromHeight(AppSizes.primaryActionHeight),
    shape: RoundedRectangleBorder(borderRadius: _radius),
    textStyle: theme.textTheme.labelLarge,
    backgroundBuilder: _gradient,
  );

  // Ink, not DecoratedBox, so the press highlight paints above the gradient.
  // A disabled button keeps the plain Material disabled look.
  static Widget _gradient(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    if (states.contains(WidgetState.disabled)) {
      return child ?? const SizedBox.shrink();
    }
    return Ink(
      decoration: BoxDecoration(
        gradient: AppGradients.primaryButton,
        borderRadius: _radius,
      ),
      child: child,
    );
  }
}
