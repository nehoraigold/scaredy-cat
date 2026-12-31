import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_movie_list_decoder.dart';
import '../fakes/sample_movies.dart';

void main() {
  const failure = MovieDataFailure();

  group('#326 AC-15: readers decode through the injected decoder', () {
    test('the bundled reader passes the asset bytes', () async {
      final decoder = RecordingMovieListDecoder(movies: SampleMovies.two);
      final reader = BundledMovieReader(
        bundle: FakeAssetBundle({
          BundledMovieReader.defaultAssetKey: MoviePayloads.twoMovies,
        }),
        decoder: decoder,
      );

      expect(await reader.readAll(), SampleMovies.two);
      expect(decoder.decoded.single, MoviePayloads.twoMovies);
    });

    test('the HTTP reader passes the response bytes', () async {
      final decoder = RecordingMovieListDecoder(movies: SampleMovies.two);
      final reader = MockBackend.withHandler(
        (_) async => http.Response.bytes(MoviePayloads.twoMovies, 200),
        decoder: decoder,
      );

      expect(await reader.readAll(), SampleMovies.two);
      expect(decoder.decoded.single, MoviePayloads.twoMovies);
    });

    test('a decoder failure after HTTP 200 stays a data failure', () async {
      final reader = MockBackend.withHandler(
        (_) async => http.Response('{oops', 200),
        decoder: RecordingMovieListDecoder(failure: failure),
      );

      await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));
    });

    test('a decoder failure in the bundled reader is a data failure', () async {
      final reader = BundledMovieReader(
        bundle: FakeAssetBundle({
          BundledMovieReader.defaultAssetKey: MoviePayloads.twoMovies,
        }),
        decoder: RecordingMovieListDecoder(failure: failure),
      );

      await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));
    });
  });

  test('#326 AC-16: HTTP failures never reach the decoder', () async {
    final handlers = <http.Response Function()>[
      () => throw http.ClientException('refused'),
      () => throw const SocketException('no route'),
    ];
    for (final handler in handlers) {
      final decoder = RecordingMovieListDecoder();
      final reader = MockBackend.withHandler(
        (_) async => handler(),
        decoder: decoder,
      );

      await expectLater(reader.readAll(), throwsA(isA<MovieNetworkFailure>()));
      expect(decoder.decoded, isEmpty);
    }
    final serverDecoder = RecordingMovieListDecoder();
    await expectLater(
      MockBackend.withHandler(
        (_) async => http.Response('', 500),
        decoder: serverDecoder,
      ).readAll(),
      throwsA(isA<MovieServerFailure>()),
    );
    expect(serverDecoder.decoded, isEmpty);
  });
}
