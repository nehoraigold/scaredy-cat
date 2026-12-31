import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources_factory.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/movies/http_movie_reader.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/data/movies/no_saved_movie_list.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_movie_list_decoder.dart';
import '../fakes/sample_movies.dart';

void main() {
  late List<Uri> requested;
  late int clientsCreated;
  late int storesCreated;
  late InMemoryMoviePayloadStore store;
  final clock = FakeWallClock();

  setUp(() {
    requested = [];
    clientsCreated = 0;
    storesCreated = 0;
    store = InMemoryMoviePayloadStore();
  });

  http.Client createClient() {
    clientsCreated++;
    return MockClient((request) async {
      requested.add(request.url);
      return http.Response.bytes(MoviePayloads.twoMovies, 200);
    });
  }

  MovieListSources create(
    String backendUrl, {
    MovieListDecoder decoder = const InlineMovieListDecoder(),
  }) => MovieListSourcesFactory.create(
    backendUrl: backendUrl,
    bundle: FakeAssetBundle({
      BundledMovieReader.defaultAssetKey: MoviePayloads.twoMovies,
    }),
    createHttpClient: createClient,
    decoder: decoder,
    createStore: () {
      storesCreated++;
      return store;
    },
    now: clock.call,
  );

  test('AC-15: a blank URL selects the bundled data and builds no client', () {
    expect(create('').reader, isA<BundledMovieReader>());
    expect(clientsCreated, 0);
  });

  test('AC-16: a whitespace-only URL selects the bundled data', () {
    expect(create('   ').reader, isA<BundledMovieReader>());
    expect(clientsCreated, 0);
  });

  test('AC-41, AC-17 (#327): a blank URL saves nothing, can never refresh, '
      'and never builds a store', () async {
    final sources = create('');

    expect(sources.saved, isA<NoSavedMovieList>());
    expect(sources.canRefresh, isFalse);
    await sources.reader.readAll();
    expect(storesCreated, 0);
  });

  test(
    'AC-17: a set URL selects the backend through the injected client',
    () async {
      final sources = create('https://example.com/');

      expect(sources.reader, isA<HttpMovieReader>());
      await sources.reader.readAll();
      expect(requested, [Uri.parse('https://example.com/v1/movies')]);
    },
  );

  test('AC-41: a set URL can refresh, saves each good download and reads it '
      'back', () async {
    final sources = create('https://example.com/');

    expect(sources.saved, isA<StoredMovieListReader>());
    expect(sources.canRefresh, isTrue);
    await sources.reader.readAll();

    expect(storesCreated, 1);
    expect(store.payload?.apiVersion, MovieApiV1.version);
    expect(store.payload?.savedAt, clock.current);
    expect((await sources.saved.read())?.movies, hasLength(2));
  });

  test('E-14 (#293): the reader saves the ETag into the store the saved '
      'reader reads, and sends it back on the next download', () async {
    final sentTags = <String?>[];
    final sources = MovieListSourcesFactory.create(
      backendUrl: 'https://example.com/',
      bundle: FakeAssetBundle(const {}),
      createHttpClient: () => MockClient((request) async {
        sentTags.add(request.headers['If-None-Match']);
        return http.Response.bytes(
          MoviePayloads.twoMovies,
          200,
          headers: {'etag': '"v1"'},
        );
      }),
      decoder: const InlineMovieListDecoder(),
      createStore: () => store,
      now: clock.call,
    );

    await sources.reader.readAll();
    await sources.reader.readAll();

    expect(sources.canRefresh, isTrue);
    expect(store.payload?.entityTag, '"v1"');
    expect((await sources.saved.read())?.movies, hasLength(2));
    expect(sentTags, [null, '"v1"']);
  });

  test('#326 AC-17: both readers decode through the given decoder', () async {
    for (final backendUrl in ['', 'https://example.com/']) {
      final decoder = RecordingMovieListDecoder(movies: SampleMovies.two);
      final reader = create(backendUrl, decoder: decoder).reader;

      expect(await reader.readAll(), SampleMovies.two, reason: backendUrl);
      expect(decoder.decoded, hasLength(1), reason: backendUrl);
    }
  });

  test('AC-1e: a URL that carries a version fails fast', () {
    expect(() => create('https://example.com/v1/'), throwsArgumentError);
    expect(clientsCreated, 0);
  });

  test('AC-41, AC-16 (#327): an invalid URL fails fast instead of using '
      'bundled '
      'data, and builds no store', () {
    for (final invalid in ['http://example.com', 'http://x', 'not a url']) {
      expect(() => create(invalid), throwsArgumentError, reason: invalid);
    }
    expect(clientsCreated, 0);
    expect(storesCreated, 0);
  });

  test('AC-19: a padded URL is trimmed and selects the backend', () async {
    final reader = create(' https://example.com/ ').reader;

    expect(reader, isA<HttpMovieReader>());
    await reader.readAll();
    expect(requested, [Uri.parse('https://example.com/v1/movies')]);
  });
}
