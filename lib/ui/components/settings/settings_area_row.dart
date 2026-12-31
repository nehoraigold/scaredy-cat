import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_tile.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// One area on the Settings menu: its glyph on a tile, its [title] over an
/// optional [summary], and a chevron. The whole row is the one tap target,
/// and screen readers hear one button: the title, then the summary.
class SettingsAreaRow extends StatelessWidget {
  const SettingsAreaRow({
    required this.glyph,
    required this.title,
    required this.onTap,
    this.summary,
    super.key,
  });

  final AppGlyph glyph;
  final String title;

  /// Null or empty shows no second line.
  final String? summary;
  final VoidCallback onTap;

  String? get _shownSummary {
    final summary = this.summary;
    return summary == null || summary.isEmpty ? null : summary;
  }

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppSpacing.settingRowVertical,
  );

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: [title, ?_shownSummary].join(DetailSeparator.spoken),
    onTap: onTap,
    excludeSemantics: true,
    child: CardRowInk(
      onTap: onTap,
      child: Padding(
        padding: _padding,
        child: Row(
          spacing: AppSpacing.settingRowGap,
          children: [
            GlyphTile(glyph),
            Expanded(child: _text(Theme.of(context).colorScheme)),
            const GlyphIcon(
              AppGlyph.rowChevron,
              color: AppSurfaceColors.chevron,
              size: AppSizes.rowChevron,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _text(ColorScheme colors) {
    final summary = _shownSummary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.rowTextGap,
      children: [
        Text(
          title,
          style: AppContentTypography.settingTitle.copyWith(
            color: colors.onSurface,
          ),
        ),
        if (summary != null)
          Text(
            summary,
            style: AppContentTypography.settingHelp.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
