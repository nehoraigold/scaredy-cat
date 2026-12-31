import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';

/// One bottom-navigation tab. Its [glyph] is the same whether or not it is
/// selected: the selected tab shows by its pill and heavier label.
class AppDestination {
  const AppDestination({
    required this.label,
    required this.glyph,
    required this.builder,
  });

  final String label;
  final AppGlyph glyph;
  final WidgetBuilder builder;
}
