import 'package:material_ui/material_ui.dart';

/// The system-font text on the background warning test screen that has no
/// match in `AppContentTypography`, from its mockups. Apart from it only to
/// keep that file within the size limit. Sizes, weights and line heights
/// only: each widget adds its color.
abstract final class AppWarningTestTypography {
  /// The line under a step's title, such as "A test warning arrives soon."
  static const TextStyle detail = TextStyle(
    fontSize: 17,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The Focus and Do Not Disturb note under the Start steps.
  static const TextStyle note = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The number in a Start step's badge.
  static const TextStyle stepNumber = TextStyle(
    fontSize: 14,
    height: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
}
