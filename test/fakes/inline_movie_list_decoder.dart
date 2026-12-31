import 'dart:typed_data';

import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

/// Decodes on the calling isolate. Widget tests need it because `compute`
/// never completes under `testWidgets`' fake async.
class InlineMovieListDecoder implements MovieListDecoder {
  const InlineMovieListDecoder();

  @override
  Future<List<Movie>> decode(Uint8List bytes) =>
      Future.sync(() => MovieApiV1.decode(bytes));
}
