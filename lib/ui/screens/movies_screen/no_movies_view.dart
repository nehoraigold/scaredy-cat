import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/decade.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/formatting/sort_filter_labels.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// Shown when no movie matches. When the list is limited to a [decade], it
/// offers to search every year instead.
class NoMoviesView extends StatelessWidget {
  const NoMoviesView({required this.decade, required this.padding, super.key});

  /// The applied decade, or null for any time.
  final Decade? decade;
  final EdgeInsets padding;

  static const title = 'No movies found';
  static const anyTimeDetail = 'Try a different title.';
  static const searchAllYears = 'Search all years';

  @override
  Widget build(BuildContext context) {
    final decade = this.decade;
    return StatusView(
      alignment: Alignment.topCenter,
      padding: padding,
      leading: const ScaredyCatLogo(
        LogoExpression.confused,
        size: AppSizes.logoStatus,
      ),
      title: title,
      detail: decade == null
          ? anyTimeDetail
          : SortFilterLabels.noMatchFrom(decade),
      action: decade == null
          ? null
          : SecondaryActionButton(
              label: searchAllYears,
              onPressed: () =>
                  context.read<MovieSortFilter>().chooseDecade(null),
            ),
    );
  }
}
