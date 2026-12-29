import 'package:scaredy_cat/data/movie_api_v1.dart';
import 'package:scaredy_cat/data/movie_list_decoder.dart';
import 'package:scaredy_cat/data/report_platform_failure.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/saved_movie_list.dart';
import 'package:scaredy_cat/domain/saved_movie_list_reader.dart';
import 'package:scaredy_cat/domain/stored_movie_payload.dart';

/// Reads the list [MoviePayloadStore] holds through the decoder of the API
/// version that wrote it. A list this build can't read counts as nothing
/// saved, and the next good download replaces it.
class StoredMovieListReader implements SavedMovieListReader {
  StoredMovieListReader({required this._store, required this._decoder});

  final MoviePayloadStore _store;
  final MovieListDecoder _decoder;

  @override
  Future<SavedMovieList?> read() async {
    try {
      final payload = await _store.read();
      if (payload == null || !_isReadable(payload)) return null;
      final movies = await _decoder.decode(payload.bytes);
      return SavedMovieList(movies, savedAt: payload.savedAt);
    } on MoviePayloadReadFailure catch (error, stack) {
      _report(error, stack);
    } on MovieDataFailure catch (error, stack) {
      _report(error, stack);
    }
    return null;
  }

  // A newer build may have written a version this one has no decoder for.
  bool _isReadable(StoredMoviePayload payload) =>
      payload.apiVersion == MovieApiV1.version;

  void _report(Object error, StackTrace stack) => reportPlatformFailure(
    error,
    stack,
    library: 'movie storage',
    action: 'reading the saved movie list',
  );
}
