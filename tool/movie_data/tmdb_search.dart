import 'tmdb_candidate.dart';
import 'tmdb_failure.dart';

/// TMDB movie search, first page of results only.
abstract interface class TmdbSearch {
  /// Throws only [TmdbFailure].
  Future<List<TmdbCandidate>> search(String title, {String? year});
}
