import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/file_movie_payload_store.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';

List<Object?> _facts(List<Movie> movies) => [
  for (final movie in movies) [movie.id, movie.title, movie.year],
];

void main() {
  test('EC-16: 1,000 films save and read back equal to the original', () async {
    final folder = Directory.systemTemp.createTempSync('saved_movie_list');
    addTearDown(() => folder.deleteSync(recursive: true));
    final store = FileMoviePayloadStore(directory: () async => folder);
    final current = CurrentMoviePayload(store: store);
    final clock = FakeWallClock();
    final payload = Uint8List.fromList(
      utf8.encode(
        jsonEncode(
          MoviePayloads.wrap([
            for (var index = 0; index < 1000; index++)
              {'id': 'tmdb-$index', 'title': 'Film $index', 'year': '$index'},
          ]),
        ),
      ),
    );

    final downloaded = await StoredMovieDownloadCache(
      current: current,
      store: store,
      decoder: const InlineMovieListDecoder(),
      now: clock.call,
    ).accept(payload, entityTag: '"v1"');
    final saved = await StoredMovieListReader(
      current: current,
      decoder: const InlineMovieListDecoder(),
    ).read();

    expect(saved?.movies, hasLength(1000));
    expect(_facts(saved!.movies), _facts(downloaded));
    expect(saved.savedAt, clock.current);
    expect((await current.read())?.entityTag, '"v1"');
  });
}
