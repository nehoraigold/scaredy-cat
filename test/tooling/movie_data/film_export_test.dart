import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movie_json_decoder.dart';

import '../../../tool/movie_data/director_matcher.dart';
import '../../../tool/movie_data/export_report.dart';
import '../../../tool/movie_data/film_export.dart';
import '../../../tool/movie_data/movie_listing.dart';
import '../../../tool/movie_data/tmdb_choices.dart';
import '../../../tool/movie_data/tmdb_resolver.dart';
import 'export_samples.dart';

final _alien = ExportSamples.listing('alien-1979');

Future<ExportReport> _export(
  String? page, {
  MovieListing? listing,
  FakeTmdbSearch? tmdb,
}) async {
  final film = listing ?? _alien;
  final report = ExportReport();
  await FilmExport(
    FakePageSource({film.url: ?page}),
    TmdbResolver(
      tmdb ??
          FakeTmdbSearch(
            byTitle: {
              film.title: [ExportSamples.candidate(348, title: film.title)],
            },
          ),
      DirectorMatcher(FakeTmdbDirectors()),
      const TmdbChoices({}),
    ),
  ).run(film, report);
  return report;
}

void main() {
  test('AC-7: a film exports its facts and nothing else', () async {
    final report = await _export(ExportSamples.page());

    expect(report.movies, [
      {
        'id': 'tmdb-348',
        'title': 'Alien',
        'director': 'Ridley Scott',
        'year': '1979',
        'runtime': '1:57:00',
        'jumpScares': [
          {'time': '0:10:00', 'type': 'major'},
          {'time': '0:20:00', 'type': 'minor'},
        ],
      },
    ]);
    expect(report.unclearMatches, isEmpty);
    expect(report.unreadablePages, isEmpty);
  });

  test('AC-9: no runtime, and no scares, are exported as such', () async {
    final report = await _export(
      ExportSamples.page(majors: [], minors: [], hasRuntime: false),
    );

    final movie = report.movies.single;
    expect(movie.containsKey('runtime'), isFalse);
    expect(movie['jumpScares'], isEmpty);
  });

  test("AC-11: every exported film passes the app's decoder", () async {
    final report = await _export(ExportSamples.page());

    final decoded = MovieJsonDecoder.decodeList(
      jsonEncode({MovieJsonDecoder.listKey: report.movies}),
    );
    expect(decoded.single.id, 'tmdb-348');
    expect(decoded.single.jumpScares, hasLength(2));
  });

  test('AC-14: an unclear film goes to review, not to the seed', () async {
    final report = await _export(ExportSamples.page(), tmdb: FakeTmdbSearch());

    expect(report.movies, isEmpty);
    expect(report.unclearMatches.single.reason, FilmExport.noClearMatch);
  });

  test('AC-21: a page that fails to parse is unreadable', () async {
    for (final html in [
      '<html>garbled',
      ExportSamples.page().replaceFirst('(1 major', '(2 major'),
    ]) {
      final report = await _export(html);

      expect(report.movies, isEmpty, reason: html);
      expect(report.unreadablePages.single.url, _alien.url);
      expect(report.unreadablePages.single.reason, isNotEmpty);
    }
  });

  test('AC-22: a failed download is unreadable', () async {
    final report = await _export(null);

    expect(report.movies, isEmpty);
    expect(report.unreadablePages.single.reason, contains('404'));
  });

  test('AC-23: a film that fails the app check is never exported', () async {
    final report = await _export(
      ExportSamples.page(majors: ['00:30:00'], minors: ['00:20:00']),
    );

    expect(report.movies, isEmpty);
    expect(report.unreadablePages.single.reason, contains('earlier'));
  });
}
