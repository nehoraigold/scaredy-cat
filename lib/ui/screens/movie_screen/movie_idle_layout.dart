import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/scare_summary.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_watch_action.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Movie before it's watched: the header, the scare counts, Watch Movie and
/// its hint, and the scares as one card of rows. A movie with no scares
/// shows a card saying so instead, because there is nothing to start. It
/// scrolls behind the floating bottom bar and ends clear of it.
class MovieIdleLayout extends StatelessWidget {
  const MovieIdleLayout(this.movie, {required this.onWatch, super.key});

  final Movie movie;
  final VoidCallback onWatch;

  static const watchLabel = MovieWatchAction.watchLabel;
  static const watchHint = MovieWatchAction.watchHint;
  static const jumpScaresHeading = 'Jump scares';

  @override
  Widget build(BuildContext context) {
    final tally = JumpScareTally(movie.jumpScares);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: _padding.copyWith(bottom: scrollEndClearance(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: movie.title,
              details: MovieDetailLines.of(movie),
              sharedTag: movie,
            ),
            const SizedBox(height: AppSpacing.headerBottom),
            if (tally.isEmpty)
              const NoJumpScaresCard()
            else
              ..._watchable(tally),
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

  List<Widget> _watchable(JumpScareTally tally) => [
    ScareSummary(tally),
    const SizedBox(height: AppSpacing.stackGap),
    MovieWatchAction(onWatch: onWatch),
    const Padding(
      padding: _headingPadding,
      child: SectionHeading(jumpScaresHeading),
    ),
    DividedCard(
      children: [
        for (final (index, jumpScare) in JumpScareSchedule(
          movie.jumpScares,
        ).inTimeOrder.indexed)
          JumpScareTile(jumpScare, followsDivider: index > 0),
      ],
    ),
  ];

  static const _headingPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.headingInset,
    top: AppSpacing.headingTop,
    bottom: AppSpacing.headingBottom,
  );
}
