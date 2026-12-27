import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One cell of the glass tab bar: its glyph over its label. The selected tab
/// fills its whole cell with a pill and has a heavier label, so selection
/// never shows by color alone. Tapping it is silent.
class GlassTab extends StatelessWidget {
  const GlassTab({
    required this.label,
    required this.glyph,
    required this.isSelected,
    required this.position,
    required this.count,
    required this.onTap,
    super.key,
  });

  static final _pill = BorderRadius.circular(AppRadius.tabPill);

  final String label;
  final AppGlyph glyph;
  final bool isSelected;

  /// This tab's index, and how many tabs there are, for screen readers.
  final int position;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = MaterialLocalizations.of(context)
        .tabLabel(tabIndex: position + 1, tabCount: count);
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: '$label\n$place',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _pill,
          enableFeedback: false,
          splashFactory: NoSplash.splashFactory,
          child: Ink(
            decoration: BoxDecoration(
              color: isSelected ? AppGlassColors.tabPill : null,
              borderRadius: _pill,
            ),
            child: _content(context),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final color = isSelected
        ? AppGlassColors.tabSelected
        : AppGlassColors.tabUnselected;
    final style = isSelected
        ? AppGlassTypography.tabLabelSelected
        : AppGlassTypography.tabLabel;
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
            style: style.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
