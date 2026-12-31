import 'dart:convert';

import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

/// Everything the app knows about backend API v1: its path and its payload
/// format. They live together so the URL and the decoder can't disagree.
abstract final class MovieApiV1 {
  static const version = 'v1';
  static const moviesPath = '$version/movies';

  /// Decodes UTF-8 JSON bytes in the v1 `/movies` shape,
  /// `{ "movies": [...] }`. Throws only [MovieDataFailure].
  static List<Movie> decode(List<int> bytes) {
    try {
      return MovieJsonDecoder.decodeList(utf8.decode(bytes));
    } on FormatException {
      throw const MovieDataFailure();
    }
  }
}
