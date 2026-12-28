import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/formatting/detail_separator.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_lines.dart';

import '../../fakes/movie_builder.dart';

const _runtime = Duration(hours: 1, minutes: 52);

List<String> _visible(Movie movie) => [
  for (final line in MovieDetailLines.of(movie)) line.visible,
];

List<String> _spoken(Movie movie) => [
  for (final line in MovieDetailLines.of(movie)) line.spoken,
];

void main() {
  test('AC-6: all three details give two lines', () {
    final movie = buildMovie(
      year: '1963',
      runtime: _runtime,
      director: 'Robert Wise',
    );

    expect(_visible(movie), ['1963 · 1 h 52 min', 'Directed by Robert Wise']);
    expect(_spoken(movie), [
      '1963, 1 hour 52 minutes',
      'Directed by Robert Wise',
    ]);
  });

  test('AC-7: only the details the movie has are shown', () {
    expect(_visible(buildMovie(year: '1963', director: 'Robert Wise')), [
      '1963',
      'Directed by Robert Wise',
    ]);
    expect(_visible(buildMovie(runtime: _runtime)), ['1 h 52 min']);
    expect(_visible(buildMovie(director: 'Robert Wise')), [
      'Directed by Robert Wise',
    ]);
  });

  test('AC-8: no details give no lines', () {
    expect(MovieDetailLines.of(buildMovie()), isEmpty);
  });

  test('AC-9: a runtime under 1 minute counts as missing', () {
    const almostAMinute = Duration(seconds: 59);
    expect(_visible(buildMovie(year: '1963', runtime: almostAMinute)), [
      '1963',
    ]);
    expect(MovieDetailLines.of(buildMovie(runtime: almostAMinute)), isEmpty);
    expect(_visible(buildMovie(runtime: const Duration(seconds: 60))), [
      '1 min',
    ]);
  });

  test('AC-10: blank year or director is missing, others are trimmed', () {
    for (final blank in ['', '  ']) {
      expect(
        MovieDetailLines.of(buildMovie(year: blank, director: blank)),
        isEmpty,
      );
    }
    expect(_visible(buildMovie(year: ' 1963 ', director: ' Robert Wise ')), [
      '1963',
      '${MovieDetailLines.directedByPrefix}Robert Wise',
    ]);
  });

  test('AC-11: the spoken runtime leaves out seconds', () {
    final movie = buildMovie(
      runtime: const Duration(hours: 1, minutes: 52, seconds: 59),
    );

    expect(_spoken(movie), ['1 hour 52 minutes']);
  });

  test('AC-12: no spoken text contains the visible separator', () {
    final movie = buildMovie(
      year: '1963',
      runtime: _runtime,
      director: 'Robert Wise',
    );

    for (final spoken in _spoken(movie)) {
      expect(spoken, isNot(contains(DetailSeparator.visible)));
    }
  });

  test('AC-13: a year that is not a plain number is shown as given', () {
    expect(_visible(buildMovie(year: '1963–1964')), ['1963–1964']);
  });
}
