import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/data/movies/no_saved_movie_list.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';

/// [MovieListSources] as the composition root builds them, over fakes.
abstract final class TestMovieListSources {
  /// A build with no backend: nothing saved, no refresh on reopen.
  static MovieListSources bundled(MovieReader reader) => MovieListSources(
    reader: reader,
    saved: const NoSavedMovieList(),
    canRefresh: false,
  );

  /// A backend build that saves its list and refreshes on reopen.
  static MovieListSources backend(
    MovieReader reader,
    SavedMovieListReader saved,
  ) => MovieListSources(reader: reader, saved: saved, canRefresh: true);
}
