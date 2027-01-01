import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';

/// The colors drawn on the glass bars that have no `ColorScheme` role, from
/// the redesign's exact values. White text and icons on glass use
/// `onSurface`, and an imminent scare uses `error`.
final class AppGlassColors {
  const AppGlassColors(this._palette);

  final AppPalette _palette;

  Color get tabSelected => _palette.tabSelected;
  Color get tabUnselected => _palette.tabUnselected;

  /// Fills the selected tab's whole cell, behind its icon and label.
  Color get tabPill => _palette.tabPill;

  /// The now-playing bar's label and its ring's progress.
  Color get onAccentMuted => _palette.onGlassAccentMuted;
  Color get ringTrack => _palette.nowPlayingRingTrack;
}
