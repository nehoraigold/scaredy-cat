import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/app/movie_reader_factory.dart';
import 'package:scaredy_cat/data/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/http_movie_reader.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_movie_list_decoder.dart';
import '../fakes/sample_movies.dart';

void main() {
  late List<Uri> requested;
  late int clientsCreated;

  setUp(() {
    requested = [];
    clientsCreated = 0;
  });

  http.Client createClient() {
    clientsCreated++;
    return MockClient((request) async {
      requested.add(request.url);
      return http.Response('{"movies": []}', 200);
    });
  }

  MovieReader create(String backendUrl) => MovieReaderFactory.create(
    backendUrl: backendUrl,
    bundle: FakeAssetBundle(),
    createHttpClient: createClient,
    decoder: const InlineMovieListDecoder(),
  );

  test('AC-15: a blank URL selects the bundled data and builds no client', () {
    expect(create(''), isA<BundledMovieReader>());
    expect(clientsCreated, 0);
  });

  test('AC-16: a whitespace-only URL selects the bundled data', () {
    expect(create('   '), isA<BundledMovieReader>());
    expect(clientsCreated, 0);
  });

  test(
    'AC-17: a set URL selects the backend through the injected client',
    () async {
      final reader = create('https://example.com/');

      expect(reader, isA<HttpMovieReader>());
      await reader.readAll();
      expect(requested, [Uri.parse('https://example.com/v1/movies')]);
    },
  );

  test('#326 AC-17: both readers decode through the given decoder', () async {
    for (final backendUrl in ['', 'https://example.com/']) {
      final decoder = RecordingMovieListDecoder(movies: SampleMovies.two);
      final reader = MovieReaderFactory.create(
        backendUrl: backendUrl,
        bundle: FakeAssetBundle({
          BundledMovieReader.defaultAssetKey: MoviePayloads.twoMovies,
        }),
        createHttpClient: createClient,
        decoder: decoder,
      );

      expect(await reader.readAll(), SampleMovies.two, reason: backendUrl);
      expect(decoder.decoded, hasLength(1), reason: backendUrl);
    }
  });

  test('AC-1e: a URL that carries a version fails fast', () {
    expect(() => create('https://example.com/v1/'), throwsArgumentError);
    expect(clientsCreated, 0);
  });

  test('AC-18: an invalid URL fails fast instead of using bundled data', () {
    for (final invalid in ['http://example.com', 'not a url']) {
      expect(() => create(invalid), throwsArgumentError, reason: invalid);
    }
    expect(clientsCreated, 0);
  });

  test('AC-19: a padded URL is trimmed and selects the backend', () async {
    final reader = create(' https://example.com/ ');

    expect(reader, isA<HttpMovieReader>());
    await reader.readAll();
    expect(requested, [Uri.parse('https://example.com/v1/movies')]);
  });
}
