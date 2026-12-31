import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';

List<MovieReader> _bothReadersOver(List<int> bytes) => [
  MockBackend.respondingBytes(bytes),
  BundledMovieReader(
    bundle: FakeAssetBundle({BundledMovieReader.defaultAssetKey: bytes}),
    decoder: const InlineMovieListDecoder(),
  ),
];

List<Object?> _describe(Movie movie) => [
  movie.title,
  movie.director,
  movie.year,
  movie.runtime,
  for (final scare in movie.jumpScares)
    [scare.time, scare.description, scare.type],
];

void main() {
  test(
    'AC-11: the same payload gives the same movies from both sources',
    () async {
      final results = [
        for (final reader in _bothReadersOver(MoviePayloads.twoMovies))
          (await reader.readAll()).map(_describe).toList(),
      ];

      expect(results.first, isNotEmpty);
      expect(results.last, results.first);
    },
  );

  test('#106 AC-25: both sources decode the runtime the same way', () async {
    for (final reader in _bothReadersOver(MoviePayloads.twoMovies)) {
      final movies = await reader.readAll();
      expect(movies.map((movie) => movie.runtime), [
        const Duration(hours: 1, minutes: 30),
        null,
      ]);
    }
  });

  test('AC-11: the same malformed payload fails the same way', () async {
    for (final bytes in MoviePayloads.malformed.values) {
      for (final reader in _bothReadersOver(bytes)) {
        await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));
      }
    }
  });
}
