import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// The `PressedFill` pressed state for Material buttons, in place of their
/// ripple and pressed overlay, whose fades are fixed and ignore reduce
/// motion.
abstract final class PressedButtonStyle {
  /// Pass to the button: the fill rounds its own corners, and the clip that
  /// Material adds for a background builder would cut into an outline.
  static const Clip clipBehavior = Clip.none;

  /// Merge a button's own style into this one, so these values win:
  /// `fill(...).merge(ownStyle)`.
  static ButtonStyle fill({
    required Color color,
    required BorderRadius borderRadius,
  }) => ButtonStyle(
    splashFactory: NoSplash.splashFactory,
    overlayColor: WidgetStateProperty.resolveWith(
      (states) => _overlay(states, color),
    ),
    backgroundBuilder: (_, states, child) => PressedFill(
      isPressed: states.contains(WidgetState.pressed),
      color: color,
      borderRadius: borderRadius,
      child: child!,
    ),
  );

  // Hover and focus keep an overlay in the pressed color, so a keyboard user
  // still sees where focus is.
  static Color? _overlay(Set<WidgetState> states, Color color) {
    if (states.contains(WidgetState.pressed)) {
      return AppSurfaceColors.noInkHighlight;
    }
    if (states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered)) {
      return color;
    }
    return null;
  }
}
