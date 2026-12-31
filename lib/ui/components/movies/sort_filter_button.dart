import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/selectable_capsule.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';

/// Opens the sort and filter sheet. It's filled while it has a
/// [spokenSummary], which screen readers hear as its value.
class SortFilterButton extends StatelessWidget {
  const SortFilterButton({
    required this.spokenSummary,
    required this.onTap,
    super.key,
  });

  static const label = 'Sort & filter';
  static const semanticLabel = 'Sort and filter';

  /// What is chosen, such as "2010s, Newest first". Null when nothing is.
  final String? spokenSummary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: semanticLabel,
    value: spokenSummary,
    onTap: onTap,
    child: SelectableCapsule(
      label: label,
      glyph: AppGlyph.sortFilter,
      isSelected: spokenSummary != null,
      onTap: onTap,
    ),
  );
}
