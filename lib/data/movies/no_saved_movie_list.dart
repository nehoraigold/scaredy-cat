import 'package:scaredy_cat/domain/movies/saved_movie_list.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';

/// For builds with no backend: the bundled list ships with the app, so
/// nothing is ever saved.
class NoSavedMovieList implements SavedMovieListReader {
  const NoSavedMovieList();

  @override
  Future<SavedMovieList?> read() async => null;
}
