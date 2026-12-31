import 'package:scaredy_cat/domain/movies/movie.dart';

/// Returns the [movies] whose title contains [query], ignoring case.
///
/// An empty query returns every movie. Input order is kept, and the result is
/// unmodifiable.
List<Movie> moviesMatchingTitle(List<Movie> movies, String query) {
  final needle = query.toLowerCase();
  return List.unmodifiable(
    movies.where((movie) => movie.title.toLowerCase().contains(needle)),
  );
}
