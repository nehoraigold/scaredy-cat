import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/director_matcher.dart';
import '../../../tool/movie_data/export_report.dart';
import '../../../tool/movie_data/film_export.dart';
import '../../../tool/movie_data/movie_listing.dart';
import '../../../tool/movie_data/movie_site.dart';
import '../../../tool/movie_data/page_source.dart';
import '../../../tool/movie_data/seed_export.dart';
import '../../../tool/movie_data/tmdb_choices.dart';
import '../../../tool/movie_data/tmdb_resolver.dart';
import '../../../tool/movie_data/tmdb_search.dart';
import 'export_samples.dart';

final _films = [
  for (final title in ['Alien', 'Halloween', 'It', 'Saw', 'Us'])
    ExportSamples.listing(title.toLowerCase(), title: title),
];

/// Every film in [_films] matches TMDB clearly, with ids 1 to 5.
final _tmdb = FakeTmdbSearch(
  byTitle: {
    for (final (index, film) in _films.indexed)
      film.title: [ExportSamples.candidate(index + 1, title: film.title)],
  },
);

Map<Uri, String> _pages(List<MovieListing> index) => {
  MovieSite.movieList: ExportSamples.index(index),
  for (final film in _films) film.url: ExportSamples.page(),
};

Future<ExportReport> _run(
  PageSource site, {
  String choices = '{}',
  TmdbSearch? tmdb,
}) {
  final parsed = TmdbChoices.parse(choices);
  final film = FilmExport(
    site,
    TmdbResolver(tmdb ?? _tmdb, DirectorMatcher(FakeTmdbDirectors()), parsed),
  );
  return SeedExport(site, film, parsed, (_) {}).run();
}

void main() {
  test('AC-24: a clean run exports every film and counts them', () async {
    final logs = <String>[];
    final site = FakePageSource(_pages(_films));
    final parsed = TmdbChoices.parse('{}');
    final film = FilmExport(
      site,
      TmdbResolver(_tmdb, DirectorMatcher(FakeTmdbDirectors()), parsed),
    );
    final report = await SeedExport(site, film, parsed, logs.add).run();

    expect(report.movies, hasLength(5));
    expect(report.unreadablePages, isEmpty);
    expect(report.summary, 'Exported 5, unclear 0, unreadable 0, skipped 0');
    expect(logs.first, '1/5 Alien');
  });

  test('AC-5: a skipped film is never downloaded', () async {
    final site = FakePageSource(_pages(_films));

    final report = await _run(site, choices: '{"saw": "skip"}');

    expect(site.reads, isNot(contains(_films[3].url)));
    expect(report.skipped, 1);
    expect(report.movies, hasLength(4));
    expect(report.summary, endsWith('skipped 1'));
  });

  test('AC-6: a film listed twice is processed once', () async {
    final site = FakePageSource(_pages([..._films, _films.first]));

    final report = await _run(site);

    expect(site.reads.where((url) => url == _films.first.url), hasLength(1));
    expect(report.movies, hasLength(5));
  });

  test('AC-17: films that share a TMDB id are both held back', () async {
    final site = FakePageSource(_pages(_films));

    final report = await _run(site, choices: '{"alien": 9, "saw": 9}');

    expect(report.movies, hasLength(3));
    expect(
      [for (final it in report.unclearMatches) (it.listing.title, it.reason)],
      [
        ('Alien', 'TMDB id 9 matched by several films'),
        ('Saw', 'TMDB id 9 matched by several films'),
      ],
    );
  });

  test('AC-18: a choice for a page not in the index is unused', () async {
    final report = await _run(
      FakePageSource(_pages(_films)),
      choices: '{"alien": 348, "not-listed": "skip"}',
    );

    expect(report.unusedChoices, ['not-listed']);
  });

  test('AC-24: unclear and unreadable films add up with the rest', () async {
    final pages = _pages(_films)..remove(_films[1].url);
    final tmdb = FakeTmdbSearch(byTitle: {..._tmdb.byTitle, 'It': []});

    final report = await _run(
      FakePageSource(pages),
      choices: '{"us": "skip"}',
      tmdb: tmdb,
    );

    expect(report.summary, 'Exported 2, unclear 1, unreadable 1, skipped 1');
  });

  test('AC-26: a movie list that fails to download stops the run', () async {
    await expectLater(_run(FakePageSource({})), throwsException);
  });

  test('AC-28: an empty movie list exports nothing', () async {
    final report = await _run(FakePageSource(_pages([])));

    expect(report.movies, isEmpty);
    expect(report.summary, 'Exported 0, unclear 0, unreadable 0, skipped 0');
  });
}
