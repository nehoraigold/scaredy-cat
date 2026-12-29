import 'director_credit.dart';
import 'movie_listing.dart';
import 'tmdb_candidate.dart';
import 'tmdb_directors.dart';
import 'tmdb_matcher.dart';

/// Picks a film out of several search results, or one whose year is off, by
/// its director.
class DirectorMatcher {
  const DirectorMatcher(this._directors);

  final TmdbDirectors _directors;

  /// The id of the candidate with the same title and director. If there are
  /// several, such as a short and its feature, the closest year wins. Null
  /// when none matches or the closest year is a tie.
  Future<int?> match(
    MovieListing listing,
    List<TmdbCandidate> candidates,
  ) async {
    final year = int.tryParse(listing.year);
    if (year == null) return null;
    final idsByGap = <int, List<int>>{};
    for (final candidate in candidates) {
      final released = int.tryParse(candidate.year ?? '');
      if (released == null || !await _isSameFilm(listing, candidate)) continue;
      idsByGap.putIfAbsent((released - year).abs(), () => []).add(candidate.id);
    }
    if (idsByGap.isEmpty) return null;
    final closest = idsByGap.keys.reduce((a, b) => a < b ? a : b);
    return switch (idsByGap[closest]) {
      [final id] => id,
      _ => null,
    };
  }

  Future<bool> _isSameFilm(
    MovieListing listing,
    TmdbCandidate candidate,
  ) async =>
      TmdbMatcher.sameTitle(candidate.title, listing.title) &&
      DirectorCredit.namesAny(
        listing.director,
        await _directors.directorsOf(candidate.id),
      );
}
