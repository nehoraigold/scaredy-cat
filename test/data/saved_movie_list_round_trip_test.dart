import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/file_movie_payload_store.dart';
import 'package:scaredy_cat/data/saving_movie_list_decoder.dart';
import 'package:scaredy_cat/data/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movie.dart';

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

    final downloaded = await SavingMovieListDecoder(
      inner: const InlineMovieListDecoder(),
      store: store,
      now: clock.call,
    ).decode(payload);
    final saved = await StoredMovieListReader(
      store: store,
      decoder: const InlineMovieListDecoder(),
    ).read();

    expect(saved?.movies, hasLength(1000));
    expect(_facts(saved!.movies), _facts(downloaded));
    expect(saved.savedAt, clock.current);
  });
}
