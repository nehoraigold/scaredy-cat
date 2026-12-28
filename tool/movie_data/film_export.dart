import 'dart:io';

import 'package:http/http.dart' as http;

import 'export_report.dart';
import 'movie_check.dart';
import 'movie_facts.dart';
import 'movie_listing.dart';
import 'movie_page.dart';
import 'page_source.dart';
import 'tmdb_resolver.dart';
import 'unclear_match.dart';
import 'unreadable_page.dart';

/// Exports one film into the report: as a seed entry, an unclear match or an
/// unreadable page. A TMDB failure isn't caught, so it stops the whole run.
class FilmExport {
  const FilmExport(this._site, this._resolver);

  final PageSource _site;
  final TmdbResolver _resolver;

  static const noClearMatch = 'no clear TMDB match';

  Future<void> run(MovieListing listing, ExportReport report) async {
    final page = await _readPage(listing, report);
    if (page == null) return;
    final lookup = await _resolver.lookUp(listing);
    final id = lookup.id;
    if (id == null) {
      report.unclearMatches.add(
        UnclearMatch(listing, lookup.candidates, noClearMatch),
      );
      return;
    }
    final movie = {'id': 'tmdb-$id', ...MovieFacts.of(listing, page)};
    final problems = MovieCheck.problems(movie);
    if (problems.isNotEmpty) {
      report.unreadablePages.add(
        UnreadablePage(listing.url, problems.join('; ')),
      );
      return;
    }
    report.exported.add((listing: listing, tmdbId: id, movie: movie));
  }

  /// Null, with the reason in the report, when the page can't be read.
  Future<MoviePage?> _readPage(
    MovieListing listing,
    ExportReport report,
  ) async {
    final String reason;
    try {
      return MoviePage.parse(await _site.read(listing.url));
    } on FormatException catch (error) {
      reason = error.message;
    } on IOException catch (error) {
      reason = '$error';
    } on http.ClientException catch (error) {
      reason = error.message;
    }
    report.unreadablePages.add(UnreadablePage(listing.url, reason));
    return null;
  }
}
