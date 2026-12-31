import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';

import 'movie_builder.dart';
import 'scare_at.dart';

void main() {
  test('AC-1: a title alone gives a valid movie with empty defaults', () {
    final movie = buildMovie(title: 'Alien');

    expect(movie.id, 'test-Alien');
    expect(movie.title, 'Alien');
    expect(movie.jumpScares, isEmpty);
    expect(movie.director, isNull);
    expect(movie.year, isNull);
    expect(movie.runtime, isNull);
    expect(movie.contentLabels, isEmpty);
  });

  test('AC-1: each named field passes through', () {
    final scares = [scareAt(seconds(5))];
    final movie = buildMovie(
      title: 'Jaws',
      jumpScares: scares,
      director: 'Steven Spielberg',
      year: '1975',
      runtime: const Duration(minutes: 124),
      contentLabels: {ContentLabel.gore},
    );

    expect(movie.jumpScares, scares);
    expect(movie.director, 'Steven Spielberg');
    expect(movie.year, '1975');
    expect(movie.runtime, const Duration(minutes: 124));
    expect(movie.contentLabels, {ContentLabel.gore});
  });

  test('AC-1: an explicit id overrides the title-derived one', () {
    expect(buildMovie(title: 'Alien', id: 'alien-1979').id, 'alien-1979');
  });

  test('AC-2: distinct titles give distinct ids, the same title the same', () {
    expect(buildMovie(title: 'A').id, isNot(buildMovie(title: 'B').id));
    expect(buildMovie(title: 'A').id, buildMovie(title: 'A').id);
  });
}
