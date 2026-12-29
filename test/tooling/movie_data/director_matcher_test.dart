import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/director_matcher.dart';
import '../../../tool/movie_data/tmdb_candidate.dart';
import 'export_samples.dart';

/// Ridley Scott directed films 1 to 9, and someone else the rest.
final _directors = FakeTmdbDirectors({
  for (var id = 1; id <= 9; id++) id: ['Ridley Scott'],
  10: ['Someone Else'],
});

Future<int?> _match(List<TmdbCandidate> found, {String year = '1979'}) =>
    DirectorMatcher(_directors)
        .match(ExportSamples.listing('alien', year: year), found);

TmdbCandidate _film(int id, {String title = 'Alien', String? year = '1979'}) =>
    ExportSamples.candidate(id, title: title, year: year);

void main() {
  test('picks the film with the right director', () async {
    expect(await _match([_film(10), _film(1)]), 1);
  });

  test('accepts a different year', () async {
    expect(await _match([_film(1, year: '1980')]), 1);
    expect(await _match([_film(1, year: '1983')]), 1);
  });

  test('the closest year wins', () async {
    expect(await _match([_film(1, year: '1976'), _film(2, year: '1980')]), 2);
  });

  group('unclear', () {
    final cases = {
      'no results': <TmdbCandidate>[],
      'another director': [_film(10)],
      'no known director': [_film(11)],
      'another title': [_film(1, title: 'Aliens')],
      'no release date': [_film(1, year: null)],
      'two films in the same year': [_film(1), _film(2)],
      'two films equally far off': [
        _film(1, year: '1978'),
        _film(2, year: '1980'),
      ],
    };
    for (final MapEntry(key: name, value: found) in cases.entries) {
      test(name, () async => expect(await _match(found), isNull));
    }

    test('no year on the site', () async {
      expect(await _match([_film(1)], year: ''), isNull);
    });
  });
}
