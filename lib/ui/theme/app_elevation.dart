import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/surface_depth.dart';

/// Depth for glass and for the raised opaque surfaces. Shadows bypass
/// [ColorScheme.shadow], which stays transparent so Material widgets never
/// cast default shadows.
///
/// Every shadow is drawn only outside the shape ([BlurStyle.outer]), as CSS
/// does, so it never darkens see-through glass and agrees with CSS at the
/// rounded corners. Each blur radius is (CSS blur / 2 − 0.5) / 0.57735, the
/// sigma Flutter derives from it, so it matches the mockup's CSS blur.
abstract final class AppElevation {
  /// Glass floats above scrolling content: CSS `0 10px 28px`.
  static const SurfaceDepth glass = SurfaceDepth(
    shadow: [
      BoxShadow(
        color: AppColors.shadow,
        blurRadius: 23.4,
        offset: Offset(0, 10),
        blurStyle: BlurStyle.outer,
      ),
    ],
    highlight: AppColors.glassHighlight,
  );

  /// A card on the background: CSS `0 16px 36px`.
  static const SurfaceDepth card = SurfaceDepth(
    shadow: [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 30.3,
        offset: Offset(0, 16),
        blurStyle: BlurStyle.outer,
      ),
    ],
    highlight: AppColors.cardHighlight,
  );

  /// A primary button: CSS `0 10px 24px`.
  static const SurfaceDepth button = SurfaceDepth(
    shadow: [
      BoxShadow(
        color: AppColors.shadow,
        blurRadius: 19.9,
        offset: Offset(0, 10),
        blurStyle: BlurStyle.outer,
      ),
    ],
    highlight: AppColors.buttonHighlight,
  );

  /// The Switch movie sheet, shadowed upward: CSS `0 -10px 40px`.
  static const SurfaceDepth sheet = SurfaceDepth(
    shadow: [
      BoxShadow(
        color: AppColors.sheetShadow,
        blurRadius: 33.8,
        offset: Offset(0, -10),
        blurStyle: BlurStyle.outer,
      ),
    ],
    highlight: AppColors.sheetHighlight,
  );

  /// How far down the top-edge highlight reaches: CSS `inset 0 1px 0`.
  static const Offset highlightOffset = Offset(0, 1);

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
}
