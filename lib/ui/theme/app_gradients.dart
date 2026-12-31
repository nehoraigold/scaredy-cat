import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/ellipse_gradient_transform.dart';

/// The gradients, built only from [AppColors]. Widgets read gradients only
/// from here, the way they read colors only through the `ColorScheme`.
abstract final class AppGradients {
  /// A violet light that fades to near-black: an ellipse 120% of the width
  /// by 46% of the height, centered at the top.
  static const Gradient background = RadialGradient(
    center: Alignment.topCenter,
    radius: 1,
    colors: [
      AppColors.backgroundGlow,
      AppColors.backgroundMid,
      AppColors.background,
    ],
    stops: [0, 0.55, 1],
    transform: EllipseGradientTransform(Alignment.topCenter, 1.2, 0.46),
  );

  /// Much fainter than [background], so the timer stays about as dark as
  /// a movie theater needs: an ellipse 110% of the width by 40% of the
  /// height, centered at the top.
  static const Gradient timerBackground = RadialGradient(
    center: Alignment.topCenter,
    radius: 1,
    colors: [AppColors.timerGlow, AppColors.background],
    stops: [0, 1],
    transform: EllipseGradientTransform(Alignment.topCenter, 1.1, 0.4),
  );

  static const Gradient card = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.surfaceHigh, AppColors.surface],
  );

  /// The Switch movie sheet.
  static const Gradient sheet = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.sheetTop, AppColors.sheetBottom],
  );

  static const Gradient primaryButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.accentFill, AppColors.accentFillDeep],
  );

  /// The tab bar, round buttons and search field, over a backdrop blur.
  static const Gradient glass = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.glass, AppColors.glassDeep],
  );

  /// [glass] without see-through, for when the blur is off.
  static const Gradient glassSolid = card;

  /// The now-playing bar: brighter violet, so it stands apart from the list.
  static const Gradient glassAccent = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.glassAccent, AppColors.glassAccentDeep],
  );

  static const Gradient glassAccentSolid = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.glassAccentSolid, AppColors.glassAccentDeepSolid],
  );

  /// The dark fade over the content and under the bottom bars, so the glass
  /// stays readable over bright rows.
  static const Gradient bottomFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.bottomFadeTop, AppColors.bottomFadeBottom],
  );

  static const Gradient timerRing = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.ringStart, AppColors.ringEnd],
  );

  /// A `BlendMode.dstIn` mask that keeps content up to [opaqueUntil] and
  /// hides it from [clearFrom], both fractions from the start to the end.
  static LinearGradient endFade({
    required double opaqueUntil,
    required double clearFrom,
  }) => LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: const [Colors.black, Colors.transparent],
    stops: [opaqueUntil, clearFrom],
  );

  /// A `BlendMode.dstIn` mask that fades content out towards its top and
  /// bottom edges, over [top] and [bottom] of its height. At 0 an edge stays
  /// fully visible.
  static LinearGradient verticalEdgeFade({
    required double top,
    required double bottom,
  }) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: const [
      Colors.transparent,
      Colors.black,
      Colors.black,
      Colors.transparent,
    ],
    stops: [0, top, 1 - bottom, 1],
  );
}
