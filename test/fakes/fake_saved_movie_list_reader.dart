import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';

/// Answers every `read()` with the list the test saved, or null.
class FakeSavedMovieListReader implements SavedMovieListReader {
  FakeSavedMovieListReader([this.saved]);

  FakeSavedMovieListReader.holding(List<Movie> movies, {DateTime? savedAt})
    : saved = SavedMovieList(movies, savedAt: savedAt ?? defaultSavedAt);

  static final defaultSavedAt = DateTime.utc(2026, 12, 1, 20);

  SavedMovieList? saved;
  int callCount = 0;

  @override
  Future<SavedMovieList?> read() async {
    callCount++;
    return saved;
  }
}
