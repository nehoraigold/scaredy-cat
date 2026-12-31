import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// The saved payload this build can read. A payload it can't read counts as
/// nothing saved, and the next good download replaces it.
class CurrentMoviePayload {
  CurrentMoviePayload({required this._store});

  final MoviePayloadStore _store;

  /// Never throws: a store read failure is reported and reads as null.
  Future<StoredMoviePayload?> read() async {
    try {
      final payload = await _store.read();
      return payload != null && _isReadable(payload) ? payload : null;
    } on MoviePayloadReadFailure catch (error, stack) {
      reportPlatformFailure(
        error,
        stack,
        library: 'movie storage',
        action: 'reading the saved movie list',
      );
      return null;
    }
  }

  // A newer build may have written a version this one has no decoder for.
  bool _isReadable(StoredMoviePayload payload) =>
      payload.apiVersion == MovieApiV1.version;
}
