import 'dart:typed_data';

import 'package:scaredy_cat/data/movies/movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

import 'inline_movie_list_decoder.dart';

/// A cache that never holds anything, so every download is unconditional and
/// only decodes. For reader tests that aren't about saving.
class UnsavedMovieDownloadCache implements MovieDownloadCache {
  const UnsavedMovieDownloadCache([
    this._decoder = const InlineMovieListDecoder(),
  ]);

  final MovieListDecoder _decoder;

  @override
  Future<StoredMoviePayload?> current() async => null;

  @override
  Future<List<Movie>> accept(Uint8List bytes, {required String? entityTag}) =>
      _decoder.decode(bytes);

  @override
  Future<List<Movie>> confirm(StoredMoviePayload saved) =>
      _decoder.decode(saved.bytes);
}
