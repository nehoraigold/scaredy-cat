import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/jump_scares/scare_level.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/spoilers/movie_page_visibility.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_sheet.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tags.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_cut_note.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_summary_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_warning_cards.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_watch_action.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/theme/app_content_label_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Movie before it's watched: the header, the scare counts or rough level,
/// Watch Movie and its hint, the cut the scare times match when it's known,
/// any warning cards, what the movie is about when that's known, and the
/// scares as one card of rows, revealing only what [visibility] allows. A movie with no scares shows a card saying
/// so instead, because there is nothing to start. It scrolls behind the
/// floating bottom bar and ends clear of it.
class MovieIdleLayout extends StatelessWidget {
  const MovieIdleLayout(
    this.movie, {
    required this.contentLabels,
    required this.visibility,
    required this.onWatch,
    super.key,
  });

  final Movie movie;

  /// The names of the movie's content labels, shown whatever [visibility]
  /// says: they reveal nothing about when or where.
  final List<String> contentLabels;
  final MoviePageVisibility visibility;
  final VoidCallback onWatch;

  static const watchLabel = MovieWatchAction.watchLabel;
  static const watchHint = MovieWatchAction.watchHint;
  static const jumpScaresHeading = ScareListCard.heading;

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
              belowDetails: contentLabels.isEmpty ? null : _labels(context),
            ),
            const SizedBox(height: AppSpacing.headerBottom),
            ...tally.isEmpty ? _nothingToWatchFor() : _watchable(tally),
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

  Widget _labels(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppContentLabelLayout.top),
    child: ContentLabelTags(
      contentLabels,
      onShowAll: () => _showAllLabels(context),
    ),
  );

  void _showAllLabels(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    unawaited(ContentLabelSheet.show(context, contentLabels));
  }

  List<Widget> _nothingToWatchFor() => [
    const NoJumpScaresCard(),
    if (movie.cut case final cut?) MovieCutNote.noJumpScares(cut),
    if (movie.description case final description?) ...[
      const SizedBox(height: AppSpacing.stackGap),
      _summary(description),
    ],
  ];

  List<Widget> _watchable(JumpScareTally tally) => [
    if (visibility.showsCounts)
      ScareSummary(tally)
    else
      ScareLevelCard(ScareLevel.of(tally.total)),
    const SizedBox(height: AppSpacing.stackGap),
    MovieWatchAction(onWatch: onWatch),
    if (movie.cut case final cut?) MovieCutNote.scareTimes(cut),
    const MovieWarningCards(),
    const SizedBox(height: AppSpacing.headingTop),
    if (movie.description case final description?) ...[
      _summary(description),
      const SizedBox(height: AppSpacing.stackGap),
    ],
    // Keyed, so a saved choice that is read after the page opened rebuilds
    // the list in that choice's starting state.
    ScareListCard(
      key: ValueKey(visibility.listStartsOpen),
      movie.jumpScares,
      showsTimes: visibility.showsScareTimes,
      startsOpen: visibility.listStartsOpen,
    ),
  ];

  // Keyed, so it stays open when that same late choice changes the blocks
  // around it.
  static Widget _summary(String description) => MovieSummaryCard(
    key: const ValueKey(MovieSummaryCard.heading),
    description,
  );
}
