import 'dart:typed_data';

import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

/// Records every payload it gets and answers with [movies], or throws
/// [failure] when one is set.
class RecordingMovieListDecoder implements MovieListDecoder {
  RecordingMovieListDecoder({this.movies = const [], this.failure});

  final List<Movie> movies;
  final MovieLoadFailure? failure;
  final List<Uint8List> decoded = [];

  @override
  Future<List<Movie>> decode(Uint8List bytes) async {
    decoded.add(bytes);
    if (failure case final failure?) throw failure;
    return movies;
  }
}
