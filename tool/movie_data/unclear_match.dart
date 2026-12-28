import 'movie_listing.dart';
import 'tmdb_candidate.dart';

/// A film the tool couldn't identify on TMDB, for the owner to decide.
class UnclearMatch {
  const UnclearMatch(this.listing, this.candidates, this.reason);

  final MovieListing listing;
  final List<TmdbCandidate> candidates;
  final String reason;

  Map<String, Object?> toJson() => {
    'page': listing.page,
    'title': listing.title,
    'year': listing.year,
    'director': listing.director,
    'reason': reason,
    'candidates': [for (final candidate in candidates) candidate.toJson()],
  };
}
