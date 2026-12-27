import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movies_matching_title.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/navigation/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The movie list, filtered by the [MovieSearch] query, as one card of rows.
/// It scrolls behind the app's floating bottom bar and ends clear of it.
class MoviesScreen extends StatelessWidget {
  final List<Movie> allMovies;

  const MoviesScreen(this.allMovies, {super.key});

  static const listHeading = 'All movies';
  static const emptyTitle = 'No movies found';
  static const emptyDetail = 'Try a different title.';

  @override
  Widget build(BuildContext context) {
    final query = context.select<MovieSearch, String>((search) => search.query);
    final movies = moviesMatchingTitle(allMovies, query);
    final bottom = AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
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
              sliver: SliverToBoxAdapter(child: _results(context, movies)),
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

  Widget _results(BuildContext context, List<Movie> movies) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: _headingPadding,
        child: SectionHeading(MoviesScreen.listHeading),
      ),
      DividedCard(
        dividerIndent: AppSpacing.rowStart,
        children: [for (final movie in movies) _row(context, movie)],
      ),
    ],
  );

  Widget _row(BuildContext context, Movie movie) =>
      MovieRow(movie: movie, onTap: () => MovieRoute.open(context, movie));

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
