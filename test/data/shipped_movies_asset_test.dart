import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<Movie>> readShippedMovies() => BundledMovieReader(
    bundle: rootBundle,
    decoder: const BackgroundMovieListDecoder(),
  ).readAll();

  test('AC-12: the shipped asset loads through the real bundle', () async {
    final movies = await readShippedMovies();

    expect(movies.length, greaterThanOrEqualTo(2));
    for (final movie in movies) {
      expect(movie.title.trim(), isNotEmpty);
    }
  });

  test(
    'AC-13: the shipped data has ordered jump scares and non-ASCII text',
    () async {
      final movies = await readShippedMovies();
      final scared = movies.where((movie) => movie.jumpScares.isNotEmpty);

      expect(scared, isNotEmpty);
      for (final movie in scared) {
        final times = movie.jumpScares.map((scare) => scare.time).toList();
        expect(times, [...times]..sort(), reason: movie.title);
      }
      final texts = [
        for (final movie in movies) ...[
          movie.title,
          for (final scare in movie.jumpScares) scare.description,
        ],
      ];
      expect(
        texts.any((text) => text.runes.any((rune) => rune > 0x7F)),
        isTrue,
      );
    },
  );

  test(
    '#106 AC-25: the sample covers movies with and without a runtime',
    () async {
      final runtimes = {
        for (final movie in await readShippedMovies())
          movie.title: movie.runtime,
      };

      expect(
        runtimes,
        allOf(
          containsPair(
            'Sample: The Hollow House',
            const Duration(hours: 1, minutes: 35),
          ),
          containsPair(
            'Sample: Whispering Pines',
            const Duration(hours: 1, minutes: 28),
          ),
          containsPair('Sample: A Quiet Evening', null),
        ),
      );
    },
  );

  test('every shipped jump scare has a description and a known type', () async {
    for (final movie in await readShippedMovies()) {
      for (final scare in movie.jumpScares) {
        final where = '${movie.title} at ${scare.time}';
        expect(scare.description.trim(), isNotEmpty, reason: where);
        expect(scare.type, isNot(JumpScareType.unknown), reason: where);
      }
    }
  });

  test('no movie ships twice', () async {
    final movies = await readShippedMovies();

    expect({
      for (final movie in movies) (movie.title, movie.year),
    }, hasLength(movies.length));
  });

  test("the shipped asset has none of the source site's text", () {
    final source = File(BundledMovieReader.defaultAssetKey).readAsStringSync();

    expect(source, isNot(contains('sourceDescription')));
  });

  test('AC-14: pubspec.yaml declares the asset under flutter: assets:', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declaration = RegExp(
      r'^  assets:\n    - assets/movies\.json$',
      multiLine: true,
    );

    expect(pubspec, matches(declaration));
  });
}
