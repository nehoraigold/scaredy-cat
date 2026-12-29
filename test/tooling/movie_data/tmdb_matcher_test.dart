import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/tmdb_candidate.dart';
import '../../../tool/movie_data/tmdb_matcher.dart';
import 'export_samples.dart';

TmdbCandidate _result(String title, String? year, {int id = 1}) =>
    TmdbCandidate(id: id, title: title, year: year);

int? _match(String title, String year, List<TmdbCandidate> results) =>
    TmdbMatcher.clearMatch(
      ExportSamples.listing('film', title: title, year: year),
      results,
    );

void main() {
  test('AC-12: one result with the same title and year is clear', () {
    expect(_match('Alien', '1979', [_result('Alien', '1979', id: 348)]), 348);
  });

  test('AC-12: ignores case, punctuation and a leading article', () {
    expect(_match('The Thing', '1982', [_result('thing!', '1982')]), 1);
    expect(
      _match('A Quiet Place', '2018', [_result('Quiet Place', '2018')]),
      1,
    );
    expect(
      _match("Freddy's Dead", '1991', [_result('Freddys Dead', '1991')]),
      1,
    );
  });

  test('a superscript sequel number equals a plain one', () {
    expect(_match('Alien 3', '1992', [_result('Alien³', '1992')]), 1);
    expect(
      _match('[REC] 3: Genesis', '2012', [_result('[REC]³ Genesis', '2012')]),
      1,
    );
  });

  group('AC-13: unclear', () {
    final cases = {
      'no results': _match('Alien', '1979', []),
      'two results, one matching': _match('Alien', '1979', [
        _result('Alien', '1979'),
        _result('Alien Resurrection', '1997', id: 2),
      ]),
      'two matching results': _match('Alien', '1979', [
        _result('Alien', '1979'),
        _result('Alien', '1979', id: 2),
      ]),
      'title differs': _match('Alien', '1979', [_result('Aliens', '1979')]),
      'year off by one': _match('Alien', '1979', [_result('Alien', '1980')]),
      'empty site year': _match('Alien', '', [_result('Alien', '')]),
      'site year not a number': _match('Alien', 'TBA', [
        _result('Alien', 'TBA'),
      ]),
      'no release date': _match('Alien', '1979', [_result('Alien', null)]),
    };
    for (final MapEntry(key: name, value: match) in cases.entries) {
      test(name, () => expect(match, isNull));
    }
  });
}
