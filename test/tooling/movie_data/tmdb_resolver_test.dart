import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/director_matcher.dart';
import '../../../tool/movie_data/tmdb_choices.dart';
import '../../../tool/movie_data/tmdb_lookup.dart';
import '../../../tool/movie_data/tmdb_resolver.dart';
import 'export_samples.dart';

final _alien = ExportSamples.listing('alien-1979');

Future<TmdbLookup> _lookUp(
  FakeTmdbSearch search, {
  String choices = '{}',
  String year = '1979',
  FakeTmdbDirectors? directors,
}) => TmdbResolver(
  search,
  DirectorMatcher(directors ?? FakeTmdbDirectors()),
  TmdbChoices.parse(choices),
).lookUp(ExportSamples.listing('alien-1979', year: year));

List<int> _ids(TmdbLookup lookup) => [
  for (final candidate in lookup.candidates) candidate.id,
];

void main() {
  test('AC-12: a clear match gives the id', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(348)],
      },
    );

    expect((await _lookUp(search)).id, 348);
    expect(search.calls, [('Alien', '1979')]);
  });

  test("AC-15: the owner's id wins and asks TMDB nothing", () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(348)],
      },
    );

    final lookup = await _lookUp(search, choices: '{"${_alien.page}": 999}');

    expect(lookup.id, 999);
    expect(search.calls, isEmpty);
  });

  test('AC-14: an unclear film lists at most 5 candidates', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [for (var id = 1; id <= 8; id++) ExportSamples.candidate(id)],
      },
    );

    final lookup = await _lookUp(search);

    expect(lookup.id, isNull);
    expect(_ids(lookup), [1, 2, 3, 4, 5]);
  });

  test('AC-14: an empty year search falls back to one without it', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(7)],
      },
      byYear: {'Alien 1979': []},
    );

    final lookup = await _lookUp(search);

    expect(lookup.id, isNull);
    expect(_ids(lookup), [7]);
    expect(search.calls, [('Alien', '1979'), ('Alien', null)]);
  });

  test('AC-13: a missing year searches once, without it', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(348)],
      },
    );

    final lookup = await _lookUp(search, year: '');

    expect(lookup.id, isNull);
    expect(_ids(lookup), [348]);
    expect(search.calls, [('Alien', null)]);
  });

  test('the director settles several results', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [
          ExportSamples.candidate(1, title: 'Alien Portrait'),
          ExportSamples.candidate(348),
        ],
      },
    );
    final directors = FakeTmdbDirectors({
      348: ['Ridley Scott'],
    });

    expect((await _lookUp(search, directors: directors)).id, 348);
  });

  test('the director settles a result found only without the year', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(348, year: '1980')],
      },
      byYear: {'Alien 1979': []},
    );
    final directors = FakeTmdbDirectors({
      348: ['Ridley Scott'],
    });

    expect((await _lookUp(search, directors: directors)).id, 348);
  });

  test('a clear match never asks for directors', () async {
    final search = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(348)],
      },
    );
    final directors = FakeTmdbDirectors();

    await _lookUp(search, directors: directors);

    expect(directors.calls, isEmpty);
  });
}
