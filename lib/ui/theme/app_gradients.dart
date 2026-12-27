import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// The gradients, built only from [AppColors]. Widgets read gradients only
/// from here, the way they read colors only through the `ColorScheme`.
abstract final class AppGradients {
  /// A violet light at the top of the screen that fades to near-black.
  static const Gradient background = RadialGradient(
    center: Alignment.topCenter,
    radius: 1.2,
    colors: [
      AppColors.backgroundGlow,
      AppColors.backgroundMid,
      AppColors.background,
    ],
    stops: [0, 0.5, 1],
  );

  /// Much fainter than [background], so the timer stays about as dark as
  /// a movie theater needs.
  static const Gradient timerBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.timerGlow, AppColors.background],
  );

  static const Gradient card = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.surfaceHigh, AppColors.surface],
  );

  static const Gradient primaryButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.accentFill, AppColors.accentFillDeep],
  );

  static const Gradient timerRing = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.ringStart, AppColors.ringEnd],
  );
}
