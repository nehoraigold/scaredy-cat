import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';

void main() {
  const key = BundledMovieReader.defaultAssetKey;
  const decoder = InlineMovieListDecoder();

  BundledMovieReader readerOver(List<int> bytes) => BundledMovieReader(
    bundle: FakeAssetBundle({key: bytes}),
    decoder: decoder,
  );

  test('the default asset key is assets/movies.json', () {
    expect(key, 'assets/movies.json');
  });

  test('AC-1: returns every movie with its fields and jump scares', () async {
    final movies = await readerOver(MoviePayloads.twoMovies).readAll();

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
    expect(movies.first.director, 'Jane Doe');
    expect(movies.first.year, '1999');
    final scares = movies.first.jumpScares;
    expect(scares.map((scare) => scare.description), ['First', 'Second']);
    expect(scares.map((scare) => scare.type), [
      JumpScareType.minor,
      JumpScareType.major,
    ]);
    expect(scares.last.time, const Duration(hours: 1, minutes: 5, seconds: 30));
    expect(movies.last.jumpScares, isEmpty);
  });

  test('AC-2: an empty array is an empty list, not a failure', () async {
    expect(await readerOver(MoviePayloads.emptyList).readAll(), isEmpty);
  });

  test('AC-3: non-ASCII text comes back unchanged', () async {
    const description = 'Café — 👻 千と千尋';
    final movies = await readerOver(
      MoviePayloads.encodeMovies([
        {
          'title': 'Amélie',
          'jumpScares': [
            {'time': '0:00:01', 'description': description},
          ],
        },
      ]),
    ).readAll();

    expect(movies.single.title, 'Amélie');
    expect(movies.single.jumpScares.single.description, description);
  });

  test('AC-7: reads the asset under a custom key', () async {
    final bundle = FakeAssetBundle({
      'other.json': MoviePayloads.encodeMovies([
        {'title': 'Other'},
      ]),
      key: MoviePayloads.twoMovies,
    });

    final movies = await BundledMovieReader(
      bundle: bundle,
      decoder: decoder,
      assetKey: 'other.json',
    ).readAll();

    expect(movies.single.title, 'Other');
    expect(bundle.loadedKeys, ['other.json']);
  });

  test('AC-9: decodes only the bytes of a sliced ByteData view', () async {
    final payload = utf8.encode(
      '{"movies":[{"id":"sliced","title":"Sliced"}]}',
    );
    final padded = Uint8List.fromList([0x7B, ...payload, 0x7B]);
    final view = ByteData.sublistView(padded, 1, padded.length - 1);
    final bundle = FakeAssetBundle()..putData(key, view);

    final movies = await BundledMovieReader(
      bundle: bundle,
      decoder: decoder,
    ).readAll();

    expect(view.offsetInBytes, 1);
    expect(movies.single.title, 'Sliced');
  });

  test('E-1: decodes 1000 movies', () async {
    final many = List.generate(1000, (index) => {'title': 'Movie $index'});

    expect(
      await readerOver(MoviePayloads.encodeMovies(many)).readAll(),
      hasLength(1000),
    );
  });
}
