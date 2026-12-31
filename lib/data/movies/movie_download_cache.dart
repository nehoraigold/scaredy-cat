import 'dart:typed_data';

import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// What HttpMovieReader keeps between downloads, so an unchanged list isn't
/// downloaded again.
abstract interface class MovieDownloadCache {
  /// The saved payload this build can read, or null. Never throws: a read
  /// failure is reported and reads as null.
  Future<StoredMoviePayload?> current();

  /// Decodes a 200 body, then saves it with [entityTag]. Throws only
  /// MovieDataFailure. A failed save is reported, never thrown.
  Future<List<Movie>> accept(Uint8List bytes, {required String? entityTag});

  /// Decodes [saved] after a 304 confirmed it current, then saves it again
  /// with the same bytes and entity tag, dated now. Throws only
  /// MovieDataFailure. A failed save is reported, never thrown.
  Future<List<Movie>> confirm(StoredMoviePayload saved);
}
