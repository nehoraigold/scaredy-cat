import 'package:scaredy_cat/domain/movies/saved_movie_list.dart';

abstract interface class SavedMovieListReader {
  /// The last list that downloaded and decoded, or null when none is saved or
  /// it can't be read. Never throws: a failure is reported, then reads as
  /// nothing saved.
  Future<SavedMovieList?> read();
}
