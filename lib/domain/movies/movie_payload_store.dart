import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// Keeps one movie payload on the device.
abstract interface class MoviePayloadStore {
  /// Null when nothing was written. Throws only `MoviePayloadReadFailure`.
  Future<StoredMoviePayload?> read();

  /// Replaces what was written, all or nothing. Throws only
  /// `MoviePayloadWriteFailure`.
  Future<void> write(StoredMoviePayload payload);
}
