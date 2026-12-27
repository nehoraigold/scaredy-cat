import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// Depth for glass, the only surfaces that float above scrolling content.
/// The shadow bypasses [ColorScheme.shadow], which stays transparent so
/// Material widgets never cast default shadows.
abstract final class AppElevation {
  /// Drawn only outside the shape ([BlurStyle.outer]), as CSS does, so it
  /// never darkens the see-through glass. A blur radius of 23.4 is the
  /// mockup's CSS blur of 28 (sigma 14).
  static const List<BoxShadow> floatingShadow = [
    BoxShadow(
      color: AppColors.shadow,
      blurRadius: 23.4,
      offset: Offset(0, 10),
      blurStyle: BlurStyle.outer,
    ),
  ];

  /// How strongly glass blurs the content scrolling behind it.
  static const double glassBlurSigma = 20;

  /// How much glass saturates the content after blurring it (1 is
  /// unchanged).
  static const double glassSaturation = 1.8;

  /// The thin edge round plain glass, and round the now-playing bar.
  static const BorderSide glassEdge = BorderSide(color: AppColors.glassEdge);
  static const BorderSide glassAccentEdge = BorderSide(
    color: AppColors.glassAccentEdge,
  );

  /// The light line just inside the top edge of every glass surface.
  static const Color glassHighlight = AppColors.glassHighlight;
  static const Offset glassHighlightOffset = Offset(0, 1);
}
