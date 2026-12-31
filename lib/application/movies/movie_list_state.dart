import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

sealed class MovieListState {
  const MovieListState();
}

final class MovieListLoading extends MovieListState {
  const MovieListLoading();
}

final class MovieListLoaded extends MovieListState {
  const MovieListLoaded(this.movies);

  final List<Movie> movies;
}

final class MovieListFailed extends MovieListState {
  const MovieListFailed(this.failure);

  final MovieLoadFailure failure;
}
