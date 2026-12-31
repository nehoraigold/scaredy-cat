import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab_content.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// One cell of the glass tab bar: its glyph over its label. The bar draws
/// the selected pill behind the cells, so it can slide between them. Tapping
/// a tab is silent, and screen readers learn of a selection at once.
class GlassTab extends StatelessWidget {
  const GlassTab({
    required this.label,
    required this.glyph,
    required this.isSelected,
    required this.selection,
    required this.position,
    required this.count,
    required this.onTap,
    super.key,
  });

  final String label;
  final AppGlyph glyph;

  /// For screen readers, which learn of a selection at once.
  final bool isSelected;

  /// How selected the tab looks, 0 to 1, so it follows the pill.
  final double selection;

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
      child: SilentTapTarget(
        onTap: onTap,
        borderRadius: AppRadius.tabPillCorners,
        // The sliding pill is the tab's only feedback, so no pressed fill.
        builder: (context, _) =>
            GlassTabContent(label: label, glyph: glyph, selection: selection),
      ),
    );
  }
}
