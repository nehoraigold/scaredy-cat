import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// The colors drawn on the glass bars that have no `ColorScheme` role, from
/// the redesign's exact values. White text and icons on glass use
/// `onSurface`, and an imminent scare uses `error`.
abstract final class AppGlassColors {
  static const Color tabSelected = AppColors.tabSelected;
  static const Color tabUnselected = AppColors.tabUnselected;

  /// Fills the selected tab's whole cell, behind its icon and label.
  static const Color tabPill = AppColors.tabPill;

  /// The now-playing bar's label and its ring's progress.
  static const Color onAccentMuted = AppColors.onGlassAccentMuted;
  static const Color ringTrack = AppColors.nowPlayingRingTrack;
}
