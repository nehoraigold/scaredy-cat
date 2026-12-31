import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/http_movie_reader.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/mock_backend.dart';

/// An [HttpMovieReader] over the real download cache and a scripted backend
/// that answers each request in turn from [answers], recording what it was
/// sent.
class ConditionalBackend {
  ConditionalBackend(this.answers);

  final List<http.Response> answers;
  final store = InMemoryMoviePayloadStore();
  final clock = FakeWallClock();

  /// When set, every request throws it instead of answering.
  Exception? networkFailure;

  /// The `If-None-Match` of every request, null where none was sent.
  final sentEntityTags = <String?>[];

  static final savedAt = DateTime.utc(2026, 12, 1);

  HttpMovieReader reader() => MockBackend.withHandler(
    (request) async {
      sentEntityTags.add(request.headers['If-None-Match']);
      if (networkFailure case final failure?) throw failure;
      return answers.removeAt(0);
    },
    cache: StoredMovieDownloadCache(
      current: CurrentMoviePayload(store: store),
      store: store,
      decoder: const InlineMovieListDecoder(),
      now: clock.call,
    ),
  );

  void save(List<int> bytes, {String? entityTag, String? version}) =>
      store.payload = StoredMoviePayload(
        bytes: Uint8List.fromList(bytes),
        apiVersion: version ?? MovieApiV1.version,
        savedAt: savedAt,
        entityTag: entityTag,
      );

  static http.Response ok(List<int> body, {String? entityTag}) =>
      http.Response.bytes(body, 200, headers: {'etag': ?entityTag});

  static http.Response notModified() => http.Response('', 304);
}
