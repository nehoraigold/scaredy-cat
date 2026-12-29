import 'tmdb_failure.dart';

/// Who directed a TMDB film.
abstract interface class TmdbDirectors {
  /// The directors' names, empty when TMDB lists none. Throws only
  /// [TmdbFailure].
  Future<List<String>> directorsOf(int id);
}
