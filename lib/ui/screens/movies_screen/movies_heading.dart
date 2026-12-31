import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/movies/movie_results.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_button.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/formatting/movies/sort_filter_labels.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The heading above the Movies list, the button that opens the sort and
/// filter sheet, and what is applied, if anything.
class MoviesHeading extends StatelessWidget {
  const MoviesHeading(this.applied, {super.key});

  final SortFilterChoice applied;

  static const allMovies = 'All movies';
  static const someMovies = 'Movies';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          SectionHeading(applied.decade == null ? allMovies : someMovies),
          SortFilterButton(
            spokenSummary: SortFilterLabels.spokenSummary(applied),
            onTap: () => _openSheet(context),
          ),
        ],
      ),
      if (SortFilterLabels.visibleSummary(applied) case final summary?)
        // The button already speaks it, as its value.
        ExcludeSemantics(child: _summary(context, summary)),
    ],
  );

  Widget _summary(BuildContext context, String summary) => Text(
    summary,
    style: AppContentTypography.rowDetail.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  // Unfocused first, or the search field would take focus again when the
  // sheet closes and bring the keyboard back.
  static void _openSheet(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(SheetShell.show<void>(context, sheet: const _LiveSheet()));
  }
}

/// The sheet over the current results, so it follows a list that changes
/// under it. It outlives the heading, which goes when nothing matches.
class _LiveSheet extends StatelessWidget {
  const _LiveSheet();

  @override
  Widget build(BuildContext context) {
    final sortFilter = context.read<MovieSortFilter>();
    return SortFilterSheet(
      results: context.watch<MovieResults>(),
      onSortChosen: sortFilter.chooseSort,
      onDecadeChosen: sortFilter.chooseDecade,
      onReset: sortFilter.reset,
    );
  }
}
