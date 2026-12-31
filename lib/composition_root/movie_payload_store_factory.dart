import 'package:path_provider/path_provider.dart';
import 'package:scaredy_cat/data/movies/file_movie_payload_store.dart';
import 'package:scaredy_cat/data/movies/shared_preferences_movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class MoviePayloadStoreFactory {
  /// Web has no file system, so it keeps the list in browser storage.
  static MoviePayloadStore create({required bool isWeb}) => isWeb
      ? SharedPreferencesMoviePayloadStore(
          SharedPreferencesAsync(),
          isWeb: true,
        )
      : FileMoviePayloadStore(directory: getApplicationSupportDirectory);
}
