import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

/// Decodes in a background isolate so a large list never stalls the UI
/// thread. On web, `compute` runs inline.
class BackgroundMovieListDecoder implements MovieListDecoder {
  const BackgroundMovieListDecoder();

  @override
  Future<List<Movie>> decode(Uint8List bytes) =>
      compute(MovieApiV1.decode, bytes);
}
