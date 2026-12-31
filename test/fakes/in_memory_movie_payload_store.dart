import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// Keeps one payload in memory. [failReads] and [failWrites] make the
/// matching calls throw, as a broken device store would.
class InMemoryMoviePayloadStore implements MoviePayloadStore {
  InMemoryMoviePayloadStore([this.payload]);

  StoredMoviePayload? payload;
  bool failReads = false;
  bool failWrites = false;
  int writeCount = 0;

  @override
  Future<StoredMoviePayload?> read() async {
    if (failReads) throw const MoviePayloadReadFailure();
    return payload;
  }

  @override
  Future<void> write(StoredMoviePayload payload) async {
    if (failWrites) throw const MoviePayloadWriteFailure();
    writeCount++;
    this.payload = payload;
  }
}
