import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/scare_summary.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Movie before it's watched: the header, the scare counts, Watch Movie and
/// its hint, and the scares as one card of rows. It scrolls behind the
/// floating bottom bar and ends clear of it.
class MovieIdleLayout extends StatelessWidget {
  const MovieIdleLayout(this.movie, {required this.onWatch, super.key});

  final Movie movie;
  final VoidCallback onWatch;

  static const watchLabel = 'Watch Movie';
  static const watchHint =
      'Tap when the movie itself begins, after trailers and ads.';
  static const jumpScaresHeading = 'Jump scares';

  @override
  Widget build(BuildContext context) {
    final bottom = AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: _padding.copyWith(bottom: bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: movie.title,
              details: MovieDetailLines.of(movie),
              sharedTag: movie,
            ),
            ..._summary(),
            PrimaryActionButton(
              label: watchLabel,
              glyph: AppGlyph.play,
              onPressed: onWatch,
            ),
            _hint(Theme.of(context).colorScheme),
            ..._jumpScares(),
          ],
        ),
      ),
    );
  }

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    0,
  );

  List<Widget> _summary() {
    final tally = JumpScareTally(movie.jumpScares);
    if (tally.isEmpty) return const [SizedBox(height: AppSpacing.headerBottom)];
    return [
      const SizedBox(height: AppSpacing.headerBottom),
      ScareSummary(tally),
      const SizedBox(height: AppSpacing.stackGap),
    ];
  }

  static const _hintPadding = EdgeInsets.fromLTRB(
    AppSpacing.hintInset,
    AppSpacing.hintTop,
    AppSpacing.hintInset,
    0,
  );

  Widget _hint(ColorScheme colors) => Padding(
    padding: _hintPadding,
    child: Text(
      watchHint,
      textAlign: TextAlign.center,
      style: AppContentTypography.hint.copyWith(color: colors.onSurfaceVariant),
    ),
  );

  static const _headingPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.headingInset,
    top: AppSpacing.headingTop,
    bottom: AppSpacing.headingBottom,
  );

  List<Widget> _jumpScares() {
    final jumpScares = JumpScareSchedule(movie.jumpScares).inTimeOrder;
    if (jumpScares.isEmpty) return const [];
    return [
      const Padding(
        padding: _headingPadding,
        child: SectionHeading(jumpScaresHeading),
      ),
      DividedCard(
        children: [
          for (final (index, jumpScare) in jumpScares.indexed)
            JumpScareTile(jumpScare, followsDivider: index > 0),
        ],
      ),
    ];
  }
}
