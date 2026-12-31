import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';

/// Reads the saved list through the decoder of the API version that wrote
/// it. A list that doesn't decode counts as nothing saved, and the next good
/// download replaces it.
class StoredMovieListReader implements SavedMovieListReader {
  StoredMovieListReader({required this._current, required this._decoder});

  final CurrentMoviePayload _current;
  final MovieListDecoder _decoder;

  @override
  Future<SavedMovieList?> read() async {
    final payload = await _current.read();
    if (payload == null) return null;
    try {
      final movies = await _decoder.decode(payload.bytes);
      return SavedMovieList(movies, savedAt: payload.savedAt);
    } on MovieDataFailure catch (error, stack) {
      reportPlatformFailure(
        error,
        stack,
        library: 'movie storage',
        action: 'reading the saved movie list',
      );
      return null;
    }
  }
}
