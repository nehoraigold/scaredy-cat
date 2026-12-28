import 'tmdb_candidate.dart';

/// The TMDB id found for a film, or the candidates the owner picks from.
class TmdbLookup {
  const TmdbLookup({this.id, this.candidates = const []});

  /// Null when there's no clear match.
  final int? id;
  final List<TmdbCandidate> candidates;
}
