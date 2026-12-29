import 'movie_listing.dart';
import 'title_text.dart';
import 'tmdb_candidate.dart';

/// Decides when a TMDB search identifies a film without the owner's help.
abstract final class TmdbMatcher {
  /// The id of the only result, when its title matches (ignoring case,
  /// punctuation and a leading article) and its year equals the site's.
  /// Null otherwise, so the director or the owner decides.
  static int? clearMatch(
    MovieListing listing,
    List<TmdbCandidate> candidates,
  ) => switch (candidates) {
    [final only]
        when int.tryParse(listing.year) != null &&
            only.year == listing.year &&
            sameTitle(only.title, listing.title) =>
      only.id,
    _ => null,
  };

  /// Ignores case, punctuation and a leading article.
  static bool sameTitle(String a, String b) =>
      TitleText.withoutArticle(a) == TitleText.withoutArticle(b);
}
