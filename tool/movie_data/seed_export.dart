import 'export_report.dart';
import 'film_export.dart';
import 'movie_index.dart';
import 'movie_listing.dart';
import 'movie_site.dart';
import 'page_source.dart';
import 'tmdb_choices.dart';

/// Exports every film on the site's full movie list.
class SeedExport {
  const SeedExport(this._site, this._film, this._choices, this._log);

  final PageSource _site;
  final FilmExport _film;
  final TmdbChoices _choices;
  final void Function(String) _log;

  /// Throws when the movie list itself can't be read.
  Future<ExportReport> run() async {
    final listings = _unique(
      MovieIndex.parse(await _site.read(MovieSite.movieList)).listings,
    );
    final report = ExportReport();
    for (final (index, listing) in listings.indexed) {
      _log('${index + 1}/${listings.length} ${listing.title}');
      if (_choices.isSkipped(listing.page)) {
        report.skip();
      } else {
        await _film.run(listing, report);
      }
    }
    report.holdBackSharedIds();
    final pages = {for (final listing in listings) listing.page};
    report.addUnusedChoices(_choices.pages.where((it) => !pages.contains(it)));
    return report;
  }

  static List<MovieListing> _unique(List<MovieListing> listings) {
    final seen = <Uri>{};
    return listings.where((listing) => seen.add(listing.url)).toList();
  }
}
