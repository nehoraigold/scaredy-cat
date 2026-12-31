import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';

import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';

void main() {
  Future<List<Uri>> requestedUrls(Uri base) async {
    final sent = <Uri>[];
    await MockBackend.withHandler((request) async {
      sent.add(request.url);
      return http.Response('{"movies": []}', 200);
    }, base: base).readAll();
    return sent;
  }

  test('AC-2a: the app adds /v1/ to a bare host address', () async {
    expect(await requestedUrls(MockBackend.baseUri), [
      Uri.parse('https://api.example.com/v1/movies'),
    ]);
  });

  test('AC-2b: the app adds /v1/ after a path prefix', () async {
    for (final raw in [
      'https://api.example.com/api/',
      'https://api.example.com/api',
    ]) {
      expect(await requestedUrls(BackendUri.parse(raw)), [
        Uri.parse('https://api.example.com/api/v1/movies'),
      ], reason: raw);
    }
  });

  test('AC-2d: a v1 body reads as MovieApiV1.decode reads it', () async {
    final bytes = MoviePayloads.twoMovies;

    final movies = await MockBackend.respondingBytes(bytes).readAll();
    final decoded = MovieApiV1.decode(bytes);

    expect(movies.map((movie) => movie.id), ['tmdb-1', 'tmdb-2']);
    expect(movies.map((movie) => movie.id), decoded.map((movie) => movie.id));
    expect(
      movies.map((movie) => movie.title),
      decoded.map((movie) => movie.title),
    );
  });
}
