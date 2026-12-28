import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A tab's glyph over its label. Color and weight cross-fade with the pill
/// when the tab is selected or left, so selection never shows by color alone.
class GlassTabContent extends StatelessWidget {
  const GlassTabContent({
    required this.label,
    required this.glyph,
    required this.isSelected,
    super.key,
  });

  final String label;
  final AppGlyph glyph;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: isSelected ? 1 : 0),
    duration: AppMotion.duration(context, AppMotion.move),
    curve: AppMotion.standard,
    builder: (_, selection, _) => _content(selection),
  );

  Widget _content(double selection) {
    final color = _color(selection);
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
  static Color _color(double selection) => switch (selection) {
    0.0 => AppGlassColors.tabUnselected,
    1.0 => AppGlassColors.tabSelected,
    _ => Color.lerp(
      AppGlassColors.tabUnselected,
      AppGlassColors.tabSelected,
      selection,
    )!,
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
