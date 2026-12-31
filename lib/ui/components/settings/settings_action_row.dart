import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// A Settings row that opens something instead of changing a value: its
/// title over optional help text, and a chevron. Screen readers hear one
/// button: the title, then the help text.
class SettingsActionRow extends StatelessWidget {
  const SettingsActionRow({
    required this.title,
    required this.onTap,
    this.helpText,
    super.key,
  });

  final String title;
  final String? helpText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: [title, ?helpText].join(DetailSeparator.spoken),
    onTap: onTap,
    excludeSemantics: true,
    child: SettingsRow(
      title: title,
      helpText: helpText,
      onTap: onTap,
      trailing: const GlyphIcon(
        AppGlyph.rowChevron,
        color: AppSurfaceColors.chevron,
        size: AppSizes.rowChevron,
      ),
    ),
  );
}
