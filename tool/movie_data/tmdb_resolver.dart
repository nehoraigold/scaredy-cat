import 'director_matcher.dart';
import 'movie_listing.dart';
import 'tmdb_choices.dart';
import 'tmdb_lookup.dart';
import 'tmdb_matcher.dart';
import 'tmdb_search.dart';

/// Finds a film's TMDB id: the owner's choice, else a clear search match,
/// else the result with the same title and director.
class TmdbResolver {
  const TmdbResolver(this._search, this._directors, this._choices);

  final TmdbSearch _search;
  final DirectorMatcher _directors;
  final TmdbChoices _choices;

  static const candidateLimit = 5;

  Future<TmdbLookup> lookUp(MovieListing listing) async {
    if (_choices.idFor(listing.page) case final id?) return TmdbLookup(id: id);
    final year = int.tryParse(listing.year) == null ? null : listing.year;
    final found = await _search.search(listing.title, year: year);
    if (TmdbMatcher.clearMatch(listing, found) case final id?) {
      return TmdbLookup(id: id);
    }
    // A wrong year on the site hides the film, so look without it too.
    final candidates = found.isEmpty && year != null
        ? await _search.search(listing.title)
        : found;
    if (await _directors.match(listing, candidates) case final id?) {
      return TmdbLookup(id: id);
    }
    return TmdbLookup(candidates: candidates.take(candidateLimit).toList());
  }
}
