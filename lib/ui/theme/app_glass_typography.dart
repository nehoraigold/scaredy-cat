import 'package:material_ui/material_ui.dart';

/// The system-font text on the glass bars, from the redesign's exact values.
/// Sizes, weights and line heights only: each widget adds its color from
/// `AppGlassColors` or the `ColorScheme`. Each `height` is the mockup's line
/// height over the font size, so none inherits Material's 1.43. The
/// now-playing time is `AppTypography.countdownCompact`.
abstract final class AppGlassTypography {
  static const TextStyle tabLabel = TextStyle(
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );

  /// Heavier than [tabLabel], so selection never shows by color alone.
  static const TextStyle tabLabelSelected = TextStyle(
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  /// Tab labels stop growing at this text scale, as Material's own tab bar
  /// did, so three of them still fit beside the search button.
  static const double tabLabelMaxTextScale = 1.3;

  static const TextStyle nowPlayingLabel = TextStyle(
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const TextStyle nowPlayingTitle = TextStyle(
    fontSize: 16,
    height: 18 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle searchInput = TextStyle(
    fontSize: 18,
    height: 21 / 18,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
}
