import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/screen_parts/keyboard_visibility.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/formatting/movies/sort_filter_labels.dart';
import 'package:scaredy_cat/ui/theme/app_no_movies_layout.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// Shown when no movie matches. When the list is limited to a [decade], it
/// offers to search every year instead. While the keyboard is up, it drops
/// the cat and moves up to keep that offer in view.
class NoMoviesView extends StatelessWidget {
  const NoMoviesView({required this.decade, required this.insets, super.key});

  /// The applied decade, or null for any time.
  final Decade? decade;

  /// The space beside and below the message; the view sets the space above.
  final EdgeInsets insets;

  static const title = 'No movies found';
  static const anyTimeDetail = 'Try a different title.';
  static const searchAllYears = 'Search all years';

  static const _cat = ScaredyCatLogo(
    LogoExpression.confused,
    size: AppSizes.logoStatus,
  );

  @override
  Widget build(BuildContext context) {
    final decade = this.decade;
    final isKeyboardUp = KeyboardVisibility.isUpOf(context);
    return StatusView(
      alignment: Alignment.topCenter,
      padding: insets.copyWith(
        top: isKeyboardUp
            ? AppNoMoviesLayout.topKeyboardUp
            : AppNoMoviesLayout.top,
      ),
      leading: isKeyboardUp ? null : _cat,
      title: title,
      detail: decade == null
          ? anyTimeDetail
          : SortFilterLabels.noMatchFrom(decade),
      action: decade == null ? null : _searchAllYearsButton(context),
    );
  }

  Widget _searchAllYearsButton(BuildContext context) => SecondaryActionButton(
    label: searchAllYears,
    onPressed: () => context.read<MovieSortFilter>().chooseDecade(null),
  );
}
