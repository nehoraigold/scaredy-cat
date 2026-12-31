import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movies_matching_title.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';
import 'package:scaredy_cat/ui/components/divided_sliver_card.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/components/pull_refresh_labels.dart';
import 'package:scaredy_cat/ui/components/pull_to_refresh_scroll_view.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/navigation/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The movie list, filtered by the [MovieSearch] query, as one card of rows.
/// It scrolls behind the app's floating bottom bar and ends clear of it.
/// With [onRefresh] it can be pulled down to update the list.
class MoviesScreen extends StatelessWidget {
  final List<Movie> allMovies;

  /// Completes with whether the list on screen changed.
  final Future<bool> Function()? onRefresh;

  const MoviesScreen(this.allMovies, {this.onRefresh, super.key});

  static const listHeading = 'All movies';
  static const emptyTitle = 'No movies found';
  static const emptyDetail = 'Try a different title.';
  static const refreshAction = 'Update movie list';
  static const refreshArmed = 'Release to update';
  static const refreshing = 'Updating movies';
  static const refreshed = 'Movies updated';

  static const _refreshLabels = PullRefreshLabels(
    armed: refreshArmed,
    refreshing: refreshing,
    updated: refreshed,
    action: refreshAction,
  );

  @override
  Widget build(BuildContext context) {
    final query = context.select<MovieSearch, String>((search) => search.query);
    final movies = moviesMatchingTitle(allMovies, query);
    final showsCounts = context.watch<ScareVisibility>().moviesList.showsCounts;
    final bottom = scrollEndClearance(context);
    return SafeArea(
      bottom: false,
      child: PullToRefreshScrollView(
        onRefresh: onRefresh,
        labels: _refreshLabels,
        slivers: [
          const SliverPadding(
            padding: _headerPadding,
            sliver: SliverToBoxAdapter(child: AppHeader()),
          ),
          if (movies.isEmpty)
            _empty(bottom)
          else
            SliverPadding(
              padding: _sides.copyWith(bottom: bottom),
              sliver: _results(movies, showsCounts: showsCounts),
            ),
        ],
      ),
    );
  }

  static const _sides = EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge);

  static const _headerPadding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    0,
  );

  static const _headingPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.headingInset,
    top: AppSpacing.headingTop,
    bottom: AppSpacing.headingBottom,
  );

  Widget _results(List<Movie> movies, {required bool showsCounts}) =>
      SliverMainAxisGroup(
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: _headingPadding,
              child: SectionHeading(MoviesScreen.listHeading),
            ),
          ),
          DividedSliverCard(
            dividerIndent: AppSpacing.rowStart,
            itemCount: movies.length,
            itemBuilder: (context, index) => MovieRow(
              movie: movies[index],
              showsScareCount: showsCounts,
              onTap: () => MovieRoute.open(context, movies[index]),
            ),
          ),
        ],
      );

  Widget _empty(double bottom) => SliverFillRemaining(
    hasScrollBody: false,
    child: StatusView(
      alignment: Alignment.topCenter,
      padding: _sides.copyWith(top: AppSpacing.statusTop, bottom: bottom),
      leading: const ScaredyCatLogo(
        LogoExpression.confused,
        size: AppSizes.logoStatus,
      ),
      title: MoviesScreen.emptyTitle,
      detail: MoviesScreen.emptyDetail,
    ),
  );
}
