import 'export_report.dart';
import 'film_export.dart';
import 'movie_index.dart';
import 'movie_listing.dart';
import 'movie_site.dart';
import 'page_source.dart';
import 'tmdb_choices.dart';
import 'unclear_match.dart';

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
        report.skipped++;
      } else {
        await _film.run(listing, report);
      }
    }
    _holdBackSharedIds(report);
    final pages = {for (final listing in listings) listing.page};
    report.unusedChoices.addAll(
      _choices.pages.where((it) => !pages.contains(it)),
    );
    return report;
  }

  static List<MovieListing> _unique(List<MovieListing> listings) {
    final seen = <Uri>{};
    return listings.where((listing) => seen.add(listing.url)).toList();
  }

  // The backend keys films by TMDB id, so two films that share one are both
  // held back for the owner instead of one silently replacing the other.
  static void _holdBackSharedIds(ExportReport report) {
    final counts = <int, int>{};
    for (final film in report.exported) {
      counts.update(film.tmdbId, (count) => count + 1, ifAbsent: () => 1);
    }
    final shared = report.exported.where((it) => counts[it.tmdbId]! > 1);
    report.unclearMatches.addAll([
      for (final film in shared)
        UnclearMatch(
          film.listing,
          const [],
          'TMDB id ${film.tmdbId} matched by several films',
        ),
    ]);
    report.exported.removeWhere((it) => counts[it.tmdbId]! > 1);
  }
}
