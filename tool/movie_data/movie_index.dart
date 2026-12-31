import 'package:scaredy_cat/domain/movies/title_text.dart';

import 'html_text.dart';
import 'movie_listing.dart';

/// The site's full movie list, searchable by title.
class MovieIndex {
  const MovieIndex(this.listings);

  factory MovieIndex.parse(String html) =>
      MovieIndex([for (final row in _row.allMatches(html)) ?_listing(row[1]!)]);

  final List<MovieListing> listings;

  static final _row = RegExp('<tr[^>]*>(.*?)</tr>', dotAll: true);
  static final _cell = RegExp('<td[^>]*>(.*?)</td>', dotAll: true);
  static final _link = RegExp('href="([^"]+)"');

  /// The movies called [title], ignoring case, punctuation and a leading
  /// article. Without any, the movies whose title contains [title].
  List<MovieListing> search(String title, {String? year}) {
    final wanted = TitleText.withoutArticle(title);
    if (wanted.isEmpty) return const [];
    final inYear = listings.where((it) => year == null || it.year == year);
    final exact = inYear
        .where((it) => TitleText.withoutArticle(it.title) == wanted)
        .toList();
    if (exact.isNotEmpty) return exact;
    return inYear
        .where((it) => TitleText.withoutArticle(it.title).contains(wanted))
        .toList();
  }

  // The header row has no `td` cells, so it yields no listing.
  static MovieListing? _listing(String row) {
    final cells = [for (final cell in _cell.allMatches(row)) cell[1]!];
    final url = cells.isEmpty ? null : _link.firstMatch(cells.first)?[1];
    if (cells.length < 3 || url == null) return null;
    return MovieListing(
      title: HtmlText.of(cells[0]),
      director: HtmlText.of(cells[1]),
      year: HtmlText.of(cells[2]),
      url: Uri.parse(url),
    );
  }
}
