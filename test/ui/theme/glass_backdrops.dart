import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

/// The translucent and solid gradient of each tint, as `GlassSurface` paints
/// them.
const glassGradients = {
  GlassTint.plain: (AppGradients.glass, AppGradients.glassSolid),
  GlassTint.accent: (AppGradients.glassAccent, AppGradients.glassAccentSolid),
};

/// The worst case behind glass: white content under the blur.
const worstBackdrop = AppColors.textPrimary;

/// Every opaque color text on [tint] can sit on: each translucent stop over
/// [worstBackdrop], and each solid stop as it is.
List<Color> glassBackdropsOf(GlassTint tint) {
  final (translucent, solid) = glassGradients[tint]!;
  return [
    for (final stop in translucent.colors)
      Color.alphaBlend(stop, worstBackdrop),
    ...solid.colors,
  ];
}
