import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/domain/saved_movie_list_reader.dart';

/// Where this build's movie list comes from, chosen once at startup.
final class MovieListSources {
  const MovieListSources({
    required this.reader,
    required this.saved,
    required this.refreshesOnReopen,
  });

  final MovieReader reader;
  final SavedMovieListReader saved;

  /// Whether reopening the app may download again. Only a backend's list can
  /// change after launch.
  final bool refreshesOnReopen;
}
