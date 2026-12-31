import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/movies/movie_results.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/cards/divided_sliver_card.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_labels.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_to_refresh_scroll_view.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_to_top_on.dart';
import 'package:scaredy_cat/ui/navigation/routes/movie_route.dart';
import 'package:scaredy_cat/ui/screens/movies_screen/movies_heading.dart';
import 'package:scaredy_cat/ui/screens/movies_screen/no_movies_view.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The [MovieResults] as one card of rows, under the heading that sorts and
/// filters them. It scrolls behind the app's floating bottom bar and ends
/// clear of it. With [onRefresh] it can be pulled down to update the list.
class MoviesScreen extends StatelessWidget {
  /// Completes with whether the list on screen changed.
  final Future<bool> Function()? onRefresh;

  const MoviesScreen({this.onRefresh, super.key});

  static const listHeading = MoviesHeading.allMovies;
  static const emptyTitle = NoMoviesView.title;
  static const emptyDetail = NoMoviesView.anyTimeDetail;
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
    final results = context.watch<MovieResults>();
    final showsCounts = context.watch<ScareVisibility>().moviesList.showsCounts;
    final bottom = scrollEndClearance(context);
    return SafeArea(
      bottom: false,
      child: PullToRefreshScrollView(
        onRefresh: onRefresh,
        labels: _refreshLabels,
        slivers: [
          SliverPadding(
            padding: _headerPadding,
            sliver: SliverToBoxAdapter(
              child: ScrollToTopOn(
                listenable: context.read<MovieSortFilter>(),
                child: const AppHeader(),
              ),
            ),
          ),
          if (results.movies.isEmpty)
            _empty(results, bottom)
          else
            SliverPadding(
              padding: _sides.copyWith(bottom: bottom),
              sliver: _list(results, showsCounts: showsCounts),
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

  Widget _list(MovieResults results, {required bool showsCounts}) =>
      SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: _headingPadding,
              child: MoviesHeading(results.applied),
            ),
          ),
          DividedSliverCard(
            dividerIndent: AppSpacing.rowStart,
            itemCount: results.movies.length,
            itemBuilder: (context, index) {
              final movie = results.movies[index];
              return MovieRow(
                movie: movie,
                showsScareCount: showsCounts,
                onTap: () => MovieRoute.open(context, movie),
              );
            },
          ),
        ],
      );

  Widget _empty(MovieResults results, double bottom) => SliverFillRemaining(
    hasScrollBody: false,
    child: NoMoviesView(
      decade: results.applied.decade,
      insets: _sides.copyWith(bottom: bottom),
    ),
  );
}
