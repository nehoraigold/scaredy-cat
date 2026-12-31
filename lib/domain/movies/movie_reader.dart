import 'package:scaredy_cat/domain/movies/movie.dart';

abstract interface class MovieReader {
  /// Completes with every available movie, or completes with an error of
  /// type `MovieLoadFailure`. No other exception type may escape.
  Future<List<Movie>> readAll();
}
