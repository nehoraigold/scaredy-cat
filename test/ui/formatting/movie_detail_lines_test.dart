import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';

import '../../fakes/full_movie.dart';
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

  test('#407 AC-10: every detail gives three lines', () {
    final movie = buildFullMovie();

    expect(_visible(movie), fullMovieLines);
    expect(_spoken(movie), fullMovieSpokenLines);
  });

  for (final (name, movie, lines) in [
    ('a rating only', buildMovie(certification: 'R'), ['Rated R']),
    (
      'a year and a rating',
      buildMovie(year: '1979', certification: 'R'),
      ['1979 · Rated R'],
    ),
    (
      'a runtime under 1 minute and a rating',
      buildMovie(runtime: const Duration(seconds: 59), certification: 'R'),
      ['Rated R'],
    ),
    (
      'genres only',
      buildMovie(genres: ['horror', 'drama']),
      ['Horror · Drama'],
    ),
    (
      'a director and genres',
      buildMovie(director: 'Ridley Scott', genres: ['horror']),
      ['Directed by Ridley Scott', 'Horror'],
    ),
    ('a cut only', buildMovie(cut: 'Theatrical'), <String>[]),
  ]) {
    test('#407 AC-11: $name leaves no empty part or line', () {
      expect(_visible(movie), lines);
    });
  }
}
