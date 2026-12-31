import 'dart:typed_data';

import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

/// Turns a movie payload into films. Throws only [MovieDataFailure].
abstract interface class MovieListDecoder {
  Future<List<Movie>> decode(Uint8List bytes);
}
