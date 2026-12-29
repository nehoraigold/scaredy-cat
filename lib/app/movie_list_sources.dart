import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/domain/saved_movie_list_reader.dart';

/// Where this build's movie list comes from, chosen once at startup.
final class MovieListSources {
  const MovieListSources({
    required this.reader,
    required this.saved,
    required this.canRefresh,
  });

  final MovieReader reader;
  final SavedMovieListReader saved;

  /// Whether the list can change after launch, so reopening and pulling may
  /// download. Only a backend's list can.
  final bool canRefresh;
}
