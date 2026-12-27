import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movies_matching_title.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movie_card.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/navigation/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The movie list, filtered by the [MovieSearch] query. It scrolls behind
/// the app's floating bottom bar and ends clear of it.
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
    final barClearance = MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(padding: _headerPadding, sliver: _header()),
          if (movies.isEmpty)
            _empty(barClearance)
          else
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.screenEdge)
                  .copyWith(bottom: AppSpacing.screenEdge + barClearance),
              sliver: _results(movies),
            ),
        ],
      ),
    );
  }

  static const _headerPadding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.screenEdge,
    AppSpacing.screenEdge,
    0,
  );

  Widget _header() => const SliverToBoxAdapter(child: AppHeader());

  Widget _results(List<Movie> movies) => SliverList.separated(
    itemCount: movies.length + 1,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.stackGap),
    itemBuilder: (context, index) => index == 0
        ? const SectionHeading(MoviesScreen.listHeading)
        : _card(context, movies[index - 1]),
  );

  Widget _card(BuildContext context, Movie movie) =>
      MovieCard(movie: movie, onTap: () => MovieRoute.open(context, movie));

  Widget _empty(double barClearance) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: EdgeInsets.only(bottom: barClearance),
      child: const StatusView(
        leading: ScaredyCatLogo(
          LogoExpression.confused,
          size: AppSizes.logoHero,
        ),
        title: MoviesScreen.emptyTitle,
        detail: MoviesScreen.emptyDetail,
      ),
    ),
  );
}
