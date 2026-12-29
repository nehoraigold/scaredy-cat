import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../tool/movie_data/movie_listing.dart';
import '../../../tool/movie_data/page_source.dart';
import '../../../tool/movie_data/tmdb_candidate.dart';
import '../../../tool/movie_data/tmdb_directors.dart';
import '../../../tool/movie_data/tmdb_search.dart';

/// Saved-style samples of the site's pages and TMDB's answers, and fakes
/// for the export's collaborators, so no test touches the network.
abstract final class ExportSamples {
  static Uri pageUrl(String page) => Uri.https('wheresthejump.com', '/$page/');

  static MovieListing listing(
    String page, {
    String title = 'Alien',
    String year = '1979',
    String director = 'Ridley Scott',
  }) => MovieListing(
    title: title,
    director: director,
    year: year,
    url: pageUrl(page),
  );

  /// The full movie list with one row per listing.
  static String index(List<MovieListing> listings) =>
      '<table><tr><th>Movie Name</th><th>Director</th><th>Year</th></tr>'
      '${listings.map(_row).join()}</table>';

  /// A film page. Each scare's site text includes [description].
  static String page({
    List<String> majors = const ['00:10:00'],
    List<String> minors = const ['00:20:00'],
    bool hasRuntime = true,
    String description = 'A cat jumps out.',
  }) {
    final scares = [
      for (final time in majors) '<strong>$time – $description</strong>',
      for (final time in minors) '$time – $description',
    ];
    return '<p>$description</p>'
        '<p><strong>Jump Scares:</strong> ${scares.length} '
        '(${majors.length} major, ${minors.length} minor)</p>'
        '${hasRuntime ? '<p><strong>Runtime:</strong> 117 minutes</p>' : ''}'
        '${scares.map((scare) => '<p>$scare</p>').join()}';
  }

  /// A TMDB `/3/search/movie` answer, trimmed to the fields the tool reads.
  static const tmdbAlien = '''
{"page":1,"results":[{"adult":false,"id":348,"original_title":"Alien","overview":"During its return to the earth…","release_date":"1979-05-25","title":"Alien","vote_average":8.2}],"total_pages":1,"total_results":1}''';

  /// [body] as UTF-8, as both sites send it.
  static http.Response response(String body, {int status = 200}) =>
      http.Response.bytes(utf8.encode(body), status);

  static TmdbCandidate candidate(
    int id, {
    String title = 'Alien',
    String? year = '1979',
  }) => TmdbCandidate(id: id, title: title, year: year);

  static String _row(MovieListing listing) =>
      '<tr><td><a href="${listing.url}">${listing.title}</a></td>'
      '<td>${listing.director}</td><td>${listing.year}</td></tr>';
}

/// Pages by URL. A missing page fails like a 404.
class FakePageSource implements PageSource {
  FakePageSource(this.pages);

  final Map<Uri, String> pages;
  final reads = <Uri>[];

  @override
  Future<String> read(Uri url) async {
    reads.add(url);
    return pages[url] ?? (throw HttpException('HTTP 404', uri: url));
  }
}

/// TMDB answers by title, and by title and year when [byYear] has one.
class FakeTmdbSearch implements TmdbSearch {
  FakeTmdbSearch({this.byTitle = const {}, this.byYear = const {}});

  final Map<String, List<TmdbCandidate>> byTitle;
  final Map<String, List<TmdbCandidate>> byYear;
  final calls = <(String, String?)>[];

  @override
  Future<List<TmdbCandidate>> search(String title, {String? year}) async {
    calls.add((title, year));
    if (year != null) return byYear['$title $year'] ?? byTitle[title] ?? [];
    return byTitle[title] ?? [];
  }
}

/// Directors by TMDB id. An unlisted film has none.
class FakeTmdbDirectors implements TmdbDirectors {
  FakeTmdbDirectors([this.byId = const {}]);

  final Map<int, List<String>> byId;
  final calls = <int>[];

  @override
  Future<List<String>> directorsOf(int id) async {
    calls.add(id);
    return byId[id] ?? [];
  }
}
