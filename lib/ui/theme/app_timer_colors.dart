import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// The colors drawn on the timer that have no `ColorScheme` role, from the
/// redesign's exact values. The ring's arc is `AppGradients.timerRing`.
abstract final class AppTimerColors {
  static const Color track = AppColors.ringTrack;

  /// The dot at the ring's tip, and the same dot when a scare is imminent.
  static const Color dot = AppColors.timerDot;
  static const Color dotImminent = AppColors.accent;

  /// A jump scare's mark, for both types: its size tells them apart.
  static const Color mark = AppColors.textPrimary;

  /// The edge of a dot that can be dragged, and what surrounds it while it's
  /// held.
  static const Color knobRim = AppColors.textPrimary;
  static const Color knobHalo = AppColors.knobHalo;

  /// A skip arrow that can't be tapped, and its number.
  static const Color skipDisabled = AppColors.skipDisabled;
}
