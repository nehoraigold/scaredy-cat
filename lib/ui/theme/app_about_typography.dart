import 'package:material_ui/material_ui.dart';

/// The system-font text on About, from `AAbout.dc.html`. Apart from
/// `AppContentTypography` only to keep that file within the size limit.
/// Sizes, weights and line heights only: the screen adds the colors.
abstract final class AppAboutTypography {
  static const TextStyle body = TextStyle(
    fontSize: 19,
    height: 1.5,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// With tabular figures, so the numbers line up.
  static const TextStyle buildInfo = TextStyle(
    fontSize: 14,
    height: 1.55,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
