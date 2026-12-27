import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// Depth for glass, the only surfaces that float above scrolling content.
/// The shadow bypasses [ColorScheme.shadow], which stays transparent so
/// Material widgets never cast default shadows.
abstract final class AppElevation {
  static const List<BoxShadow> floatingShadow = [
    BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 4)),
  ];

  /// How strongly glass blurs the content scrolling behind it.
  static const double glassBlurSigma = 20;

  /// The thin light edge round every glass surface.
  static const BorderSide glassEdge = BorderSide(color: AppColors.glassEdge);
}
