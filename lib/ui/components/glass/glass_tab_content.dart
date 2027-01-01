import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A tab's glyph over its label. Color and weight follow [selection], from 0
/// (unselected) to 1 (selected), so they cross-fade with the pill, and
/// selection never shows by color alone.
class GlassTabContent extends StatelessWidget {
  const GlassTabContent({
    required this.label,
    required this.glyph,
    required this.selection,
    super.key,
  });

  final String label;
  final AppGlyph glyph;
  final double selection;

  @override
  Widget build(BuildContext context) {
    final color = _color(AppLook.of(context).glass);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.tabIconGap,
      children: [
        GlyphIcon(glyph, color: color),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppGlassTypography.tabLabelMaxTextScale,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: _style(selection).copyWith(color: color),
          ),
        ),
      ],
    );
  }

  // The ends return the tokens themselves, so a tab at rest paints exactly
  // as before the cross-fade existed.
  Color _color(AppGlassColors colors) => switch (selection) {
    0.0 => colors.tabUnselected,
    1.0 => colors.tabSelected,
    _ => Color.lerp(colors.tabUnselected, colors.tabSelected, selection)!,
  };

  static TextStyle _style(double selection) => switch (selection) {
    0.0 => AppGlassTypography.tabLabel,
    1.0 => AppGlassTypography.tabLabelSelected,
    _ => TextStyle.lerp(
      AppGlassTypography.tabLabel,
      AppGlassTypography.tabLabelSelected,
      selection,
    )!,
  };
}
