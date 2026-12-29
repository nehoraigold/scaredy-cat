import 'dart:typed_data';

import 'package:scaredy_cat/data/movie_api_v1.dart';
import 'package:scaredy_cat/data/movie_list_decoder.dart';
import 'package:scaredy_cat/data/report_platform_failure.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/stored_movie_payload.dart';

/// Saves a downloaded payload, only after [_inner] decodes it, so invalid
/// data never replaces a good list.
class SavingMovieListDecoder implements MovieListDecoder {
  SavingMovieListDecoder({
    required this._inner,
    required this._store,
    required this._now,
  });

  final MovieListDecoder _inner;
  final MoviePayloadStore _store;
  final DateTime Function() _now;

  @override
  Future<List<Movie>> decode(Uint8List bytes) async {
    final movies = await _inner.decode(bytes);
    await _save(bytes);
    return movies;
  }

  // A full disk must not fail a good download, so the failure is reported
  // and the films are still returned.
  Future<void> _save(Uint8List bytes) async {
    final payload = StoredMoviePayload(
      bytes: bytes,
      apiVersion: MovieApiV1.version,
      savedAt: _now(),
    );
    try {
      await _store.write(payload);
    } on MoviePayloadWriteFailure catch (error, stack) {
      reportPlatformFailure(
        error,
        stack,
        library: 'movie storage',
        action: 'saving the movie list',
      );
    }
  }
}
