import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_results.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';

/// The viewer's sort and filter, and the [MovieResults] worked out from it,
/// the list, the search and what the list may reveal.
abstract final class MovieResultsProviders {
  static List<SingleChildWidget> build() => [
    ChangeNotifierProvider(create: (_) => MovieSortFilter()),
    ProxyProvider4<
      MovieListController,
      MovieSearch,
      MovieSortFilter,
      ScareVisibility,
      MovieResults
    >(
      update: (_, list, search, sortFilter, visibility, _) => MovieResults.of(
        _moviesOf(list.state),
        query: search.query,
        choice: sortFilter.choice,
        showsScareCounts: visibility.moviesList.showsCounts,
      ),
    ),
  ];

  static List<Movie> _moviesOf(MovieListState state) => switch (state) {
    MovieListLoaded(:final movies) => movies,
    MovieListLoading() || MovieListFailed() => const [],
  };
}
