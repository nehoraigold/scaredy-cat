import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/glass/saturation_matrix.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

/// How much of the blur's reach white text can cover. The brightest rows
/// on any tab are movie cards: a 17 dp white title and a muted line in a
/// 70 dp row. Their glyphs ink far less than a tenth of the area a sigma-20
/// blur averages over, so a tenth is a generous bound.
const whiteInkCoverage = 0.1;

/// The brightest content a tab can put behind the bars once blurred: the top
/// of a movie card with its white text spread through it.
final brightestBlurredContent = Color.lerp(
  AppColors.surfaceHigh,
  AppColors.textPrimary,
  whiteInkCoverage,
)!;

/// [content] after glass saturates it, as `GlassSurface` does after the
/// blur. The dark fade under the bars is left out: it only darkens, so
/// leaving it out is the worst case.
Color saturated(Color content) {
  final m = saturationMatrix(AppElevation.glassSaturation);
  double channel(int row) =>
      (m[row * 5] * content.r +
              m[row * 5 + 1] * content.g +
              m[row * 5 + 2] * content.b)
          .clamp(0, 1);
  return Color.from(
    alpha: 1,
    red: channel(0),
    green: channel(1),
    blue: channel(2),
  );
}

/// Every opaque color text on [tint] can sit on: each translucent stop over
/// [content] once saturated, and each solid stop as it is.
List<Color> glassBackdropsOf(GlassTint tint, {Color? content}) {
  final behind = saturated(content ?? brightestBlurredContent);
  return [
    for (final stop in tint.gradientIn(AppLook.standard).colors)
      Color.alphaBlend(stop, behind),
    ...tint.solidGradientIn(AppLook.standard).colors,
  ];
}
