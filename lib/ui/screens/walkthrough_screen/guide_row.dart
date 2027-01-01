import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_tile.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row_text.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One thing to do, as a row in a card: its [glyph] on a tile, then a
/// [title] over a [text]. It takes no taps, and screen readers hear one node.
class GuideRow extends StatelessWidget {
  const GuideRow({
    required this.glyph,
    required this.title,
    required this.text,
    super.key,
  });

  final AppGlyph glyph;
  final String title;
  final String text;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppSpacing.settingRowVertical,
  );

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: _padding,
      child: Row(
        spacing: AppSpacing.settingRowGap,
        children: [
          GlyphTile(glyph),
          Expanded(
            child: SettingsRowText(title: title, helpText: text),
          ),
        ],
      ),
    ),
  );
}
