import 'package:material_ui/material_ui.dart';

/// The variable display font's axis values for one text style.
abstract final class DisplayAxes {
  static const double minOpticalSize = 12;
  static const double maxOpticalSize = 96;

  /// `opsz` follows the declared size, as CSS's automatic optical sizing
  /// does, clamped to the font's range. `wght` is set explicitly because
  /// not every renderer maps [FontWeight] onto a variable font's axis.
  static List<FontVariation> of({
    required double fontSize,
    required FontWeight fontWeight,
  }) => [
    FontVariation.opticalSize(
      fontSize.clamp(minOpticalSize, maxOpticalSize).toDouble(),
    ),
    FontVariation.weight(fontWeight.value.toDouble()),
  ];
}
