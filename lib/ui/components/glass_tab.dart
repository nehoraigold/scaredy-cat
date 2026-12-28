import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glass_tab_content.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// One cell of the glass tab bar: its glyph over its label. The bar draws
/// the selected pill behind the cells, so it can slide between them. Tapping
/// a tab is silent, and screen readers learn of a selection at once.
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
          child: GlassTabContent(
            label: label,
            glyph: glyph,
            isSelected: isSelected,
          ),
        ),
      ),
    );
  }
}
