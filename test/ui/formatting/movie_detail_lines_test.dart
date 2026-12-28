import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/formatting/detail_separator.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_lines.dart';

const _runtime = Duration(hours: 1, minutes: 52);

Movie _movie({String? year, Duration? runtime, String? director}) => Movie(
  id: 'test-the-haunting',
  title: 'The Haunting',
  jumpScares: const [],
  year: year,
  runtime: runtime,
  director: director,
);

List<String> _visible(Movie movie) => [
  for (final line in MovieDetailLines.of(movie)) line.visible,
];

List<String> _spoken(Movie movie) => [
  for (final line in MovieDetailLines.of(movie)) line.spoken,
];

void main() {
  test('AC-6: all three details give two lines', () {
    final movie = _movie(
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
    expect(_visible(_movie(year: '1963', director: 'Robert Wise')), [
      '1963',
      'Directed by Robert Wise',
    ]);
    expect(_visible(_movie(runtime: _runtime)), ['1 h 52 min']);
    expect(_visible(_movie(director: 'Robert Wise')), [
      'Directed by Robert Wise',
    ]);
  });

  test('AC-8: no details give no lines', () {
    expect(MovieDetailLines.of(_movie()), isEmpty);
  });

  test('AC-9: a runtime under 1 minute counts as missing', () {
    const almostAMinute = Duration(seconds: 59);
    expect(_visible(_movie(year: '1963', runtime: almostAMinute)), ['1963']);
    expect(MovieDetailLines.of(_movie(runtime: almostAMinute)), isEmpty);
    expect(_visible(_movie(runtime: const Duration(seconds: 60))), ['1 min']);
  });

  test('AC-10: blank year or director is missing, others are trimmed', () {
    for (final blank in ['', '  ']) {
      expect(
        MovieDetailLines.of(_movie(year: blank, director: blank)),
        isEmpty,
      );
    }
    expect(_visible(_movie(year: ' 1963 ', director: ' Robert Wise ')), [
      '1963',
      '${MovieDetailLines.directedByPrefix}Robert Wise',
    ]);
  });

  test('AC-11: the spoken runtime leaves out seconds', () {
    final movie = _movie(
      runtime: const Duration(hours: 1, minutes: 52, seconds: 59),
    );

    expect(_spoken(movie), ['1 hour 52 minutes']);
  });

  test('AC-12: no spoken text contains the visible separator', () {
    final movie = _movie(
      year: '1963',
      runtime: _runtime,
      director: 'Robert Wise',
    );

    for (final spoken in _spoken(movie)) {
      expect(spoken, isNot(contains(DetailSeparator.visible)));
    }
  });

  test('AC-13: a year that is not a plain number is shown as given', () {
    expect(_visible(_movie(year: '1963–1964')), ['1963–1964']);
  });
}
