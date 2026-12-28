import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/movie_catalog.dart';

Map<String, Object?> _movie(
  String id,
  String title,
  String year, [
  String? director,
]) => {'id': id, 'title': title, 'year': year, 'director': ?director};

void main() {
  final catalog = MovieCatalog([
    _movie('tmdb-348', 'Alien', '1979'),
    _movie('tmdb-458723', 'Us', '2019'),
  ]);

  test('AC-23: adds a movie in title order, ignoring a leading article', () {
    final titles = catalog
        .add(_movie('tmdb-565', 'The Ring', '2002'))
        .movies
        .map((movie) => movie['title']);

    expect(titles, ['Alien', 'The Ring', 'Us']);
  });

  test('AC-22: replaces the movie with the same id, even if retitled', () {
    final movies = catalog
        .add(_movie('tmdb-458723', 'Us (Extended)', '2020', 'Jordan Peele'))
        .movies;

    expect(movies, hasLength(2));
    expect(movies.last['title'], 'Us (Extended)');
    expect(movies.last['director'], 'Jordan Peele');
  });

  test('AC-22: keeps a movie with the same title and year but another id', () {
    expect(catalog.add(_movie('tmdb-1', 'Us', '2019')).movies, hasLength(3));
  });

  test('AC-20: parses the object shape with ids', () {
    final parsed = MovieCatalog.parse(catalog.render());

    expect(parsed.movies.map((movie) => movie['id']), [
      'tmdb-348',
      'tmdb-458723',
    ]);
  });

  test('AC-20: rejects any other shape', () {
    for (final json in <Object?>[
      [_movie('tmdb-348', 'Alien', '1979')],
      {'films': <Object?>[]},
      {'movies': 'Alien'},
    ]) {
      expect(
        () => MovieCatalog.parse(jsonEncode(json)),
        throwsFormatException,
        reason: '$json',
      );
    }
  });

  test('AC-21: render then parse round-trips every film and id', () {
    final roundTrip = MovieCatalog.parse(catalog.render());

    expect(roundTrip.movies, catalog.movies);
    expect(jsonDecode(catalog.render()), {'movies': catalog.movies});
  });

  test('AC-13: the shipped file is exactly what the tool writes', () {
    final source = File('assets/movies.json').readAsStringSync();
    final shipped = MovieCatalog.parse(source);

    expect(shipped.add(shipped.movies.first).render(), source);
  });
}
