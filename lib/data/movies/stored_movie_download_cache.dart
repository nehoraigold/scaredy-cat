import 'dart:typed_data';

import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// Saves a payload only after [_decoder] decodes it, so invalid data never
/// replaces a good list.
class StoredMovieDownloadCache implements MovieDownloadCache {
  StoredMovieDownloadCache({
    required this._current,
    required this._store,
    required this._decoder,
    required this._now,
  });

  final CurrentMoviePayload _current;
  final MoviePayloadStore _store;
  final MovieListDecoder _decoder;
  final DateTime Function() _now;

  @override
  Future<StoredMoviePayload?> current() => _current.read();

  @override
  Future<List<Movie>> accept(Uint8List bytes, {required String? entityTag}) =>
      _decodeThenSave(bytes, entityTag);

  @override
  Future<List<Movie>> confirm(StoredMoviePayload saved) =>
      _decodeThenSave(saved.bytes, saved.entityTag);

  Future<List<Movie>> _decodeThenSave(Uint8List bytes, String? tag) async {
    final movies = await _decoder.decode(bytes);
    await _save(
      StoredMoviePayload(
        bytes: bytes,
        apiVersion: MovieApiV1.version,
        savedAt: _now(),
        entityTag: tag,
      ),
    );
    return movies;
  }

  // A full disk must not fail a good download, so the failure is reported
  // and the films are still returned.
  Future<void> _save(StoredMoviePayload payload) async {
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
