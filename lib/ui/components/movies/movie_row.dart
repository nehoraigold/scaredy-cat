import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/scare_level.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/formatting/jump_scares/format_scare_count.dart';
import 'package:scaredy_cat/ui/formatting/jump_scares/scare_level_label.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One movie in the Movies card, as a row that opens the movie when tapped
/// anywhere on it.
class MovieRow extends StatelessWidget {
  const MovieRow({
    required this.movie,
    required this.showsScareCount,
    required this.onTap,
    super.key,
  });

  final Movie movie;

  /// Without it, a movie with jump scares shows its scare level instead.
  final bool showsScareCount;
  final VoidCallback onTap;

  List<String> get _details => [
    ?movie.year,
    _scareAmount(movie.jumpScares.length),
  ];

  String _scareAmount(int scares) => showsScareCount || scares == 0
      ? formatScareCount(scares)
      : ScareLevelLabel.of(ScareLevel.of(scares));

  @override
  Widget build(BuildContext context) {
    // One node with one label, so the visible separator is never read out.
    return Semantics(
      button: true,
      label: [movie.title, ..._details].join(DetailSeparator.spoken),
      onTap: onTap,
      excludeSemantics: true,
      child: CardRowInk(onTap: onTap, child: _row(context)),
    );
  }

  static const _padding = EdgeInsetsDirectional.fromSTEB(
    AppSpacing.rowStart,
    AppSpacing.rowVertical,
    AppSpacing.rowEnd,
    AppSpacing.rowVertical,
  );

  Widget _row(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.movieRowMinHeight),
    child: Padding(
      padding: _padding,
      child: Row(
        spacing: AppSpacing.rowGap,
        children: [
          Expanded(child: _text(Theme.of(context).colorScheme)),
          GlyphIcon(
            AppGlyph.rowChevron,
            color: AppLook.of(context).surface.chevron,
            size: AppSizes.rowChevron,
          ),
        ],
      ),
    ),
  );

  Widget _text(ColorScheme colors) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.rowTextGap,
    children: [
      Text(
        movie.title,
        style: AppContentTypography.rowTitle.copyWith(color: colors.onSurface),
      ),
      Text(
        _details.join(DetailSeparator.visible),
        style: AppContentTypography.rowDetail.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
