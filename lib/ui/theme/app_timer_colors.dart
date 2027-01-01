import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';

/// The colors drawn on the timer that have no `ColorScheme` role, from the
/// redesign's exact values. The ring's arc is `AppGradients.timerRing`.
final class AppTimerColors {
  const AppTimerColors(this._palette);

  final AppPalette _palette;

  Color get track => _palette.outline;

  /// The dot at the ring's tip, and the same dot when a scare is imminent.
  Color get dot => _palette.timerDot;
  Color get dotImminent => _palette.accent;

  /// A jump scare's mark, for both types: its size tells them apart.
  Color get mark => _palette.textPrimary;

  /// The edge of a dot that can be dragged, and what surrounds it while it's
  /// held.
  Color get knobRim => _palette.textPrimary;
  Color get knobHalo => _palette.knobHalo;

  /// A skip arrow that can't be tapped, and its number.
  Color get skipDisabled => _palette.skipDisabled;
}
