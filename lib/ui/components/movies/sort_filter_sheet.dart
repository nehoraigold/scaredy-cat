import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie_results.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/text_action_button.dart';
import 'package:scaredy_cat/ui/components/choices/choice_pill_group.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/formatting/movies/sort_filter_labels.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The sorts and release decades that [results] offers, with the applied
/// ones selected. A choice applies at once and keeps the sheet open.
class SortFilterSheet extends StatelessWidget {
  const SortFilterSheet({
    required this.results,
    required this.onSortChosen,
    required this.onDecadeChosen,
    required this.onReset,
    super.key,
  });

  final MovieResults results;
  final ValueChanged<MovieSort> onSortChosen;

  /// Called with null for any time.
  final ValueChanged<Decade?> onDecadeChosen;
  final VoidCallback onReset;

  static const heading = 'Sort and filter';
  static const sortTitle = 'Sort by';
  static const decadeTitle = 'Released';
  static const resetLabel = 'Reset';

  @override
  Widget build(BuildContext context) => SheetShell(
    heading: heading,
    gap: AppSpacing.lg,
    bodyBottom: AppSpacing.none,
    textInset: AppSpacing.none,
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [_sorts(), _decades()],
    ),
    actions: [
      _showMovies(context),
      TextActionButton(label: resetLabel, onPressed: onReset),
    ],
  );

  Widget _sorts() => ChoicePillGroup(
    title: sortTitle,
    labels: results.sorts.map(SortFilterLabels.sort).toList(),
    selectedIndex: results.sorts.indexOf(results.applied.sort),
    onSelected: (index) => onSortChosen(results.sorts[index]),
  );

  Widget _decades() {
    final options = [null, ...results.decades];
    return ChoicePillGroup(
      title: decadeTitle,
      labels: [
        SortFilterLabels.anyTime,
        ...results.decades.map(SortFilterLabels.decade),
      ],
      selectedIndex: options.indexOf(results.applied.decade),
      onSelected: (index) => onDecadeChosen(options[index]),
    );
  }

  // Merged, so the label, the tap and the live region are one node and a
  // changed count is announced.
  Widget _showMovies(BuildContext context) => MergeSemantics(
    child: Semantics(
      liveRegion: true,
      child: PrimaryActionButton(
        label: SortFilterLabels.showMovies(results.movies.length),
        onPressed: () => SheetShell.close<void>(context),
      ),
    ),
  );
}
