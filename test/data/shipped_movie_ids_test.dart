import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';

import '../fakes/inline_movie_list_decoder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Object? shippedJson() =>
      jsonDecode(File(BundledMovieReader.defaultAssetKey).readAsStringSync());

  List<Map<String, Object?>> shippedFilms() =>
      ((shippedJson()! as Map<String, Object?>)['movies']! as List<Object?>)
          .cast<Map<String, Object?>>();

  test('#279 AC-11: the asset is an object whose only key is "movies"', () {
    expect((shippedJson()! as Map<String, Object?>).keys, ['movies']);
  });

  test('#279 AC-12: every film has a unique id in the agreed format', () {
    final films = shippedFilms();
    final ids = [for (final film in films) film['id']];

    expect(ids.toSet(), hasLength(films.length));
    for (final film in films) {
      final isSample = '${film['title']}'.startsWith('Sample: ');
      final format = isSample
          ? RegExp(r'^sample-[a-z0-9-]+$')
          : RegExp(r'^tmdb-\d+$');
      expect(film['id'], matches(format), reason: '${film['title']}');
    }
  });

  test('#279 AC-13: id is the first key of every film', () {
    for (final film in shippedFilms()) {
      expect(film.keys.first, 'id', reason: '${film['title']}');
    }
  });

  test('#279 AC-15: the bundled reader returns the films with ids', () async {
    final movies = await BundledMovieReader(
      bundle: rootBundle,
      decoder: const InlineMovieListDecoder(),
    ).readAll();

    expect(movies.map((movie) => movie.id), [
      for (final film in shippedFilms()) film['id'],
    ]);
  });
}
