import 'package:scaredy_cat/domain/movies/movie.dart';

/// The last movie list that downloaded and decoded, and when it did.
final class SavedMovieList {
  const SavedMovieList(this.movies, {required this.savedAt});

  final List<Movie> movies;
  final DateTime savedAt;
}
