import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/movies/entity_tag.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/movie_download_cache.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// Downloads the movie list, asking the backend to skip the body when the
/// saved list's ETag is still current.
class HttpMovieReader implements MovieReader {
  HttpMovieReader({
    required this._client,
    required this._cache,
    required Uri baseUri,
    this._timeout = defaultTimeout,
  }) : _moviesUri = baseUri.resolve(MovieApiV1.moviesPath);

  static const defaultTimeout = Duration(seconds: 15);
  static const _okStatus = 200;
  static const _notModifiedStatus = 304;

  final http.Client _client;
  final MovieDownloadCache _cache;
  final Uri _moviesUri;
  final Duration _timeout;

  @override
  Future<List<Movie>> readAll() async {
    final saved = await _cache.current();
    if (saved?.entityTag == null) return _fresh();
    return _conditional(saved!);
  }

  // A saved file that no longer decodes must not hide behind 304s forever,
  // so it is downloaded again once, unconditionally.
  Future<List<Movie>> _conditional(StoredMoviePayload saved) async {
    final response = await _fetch(entityTag: saved.entityTag);
    if (response.statusCode != _notModifiedStatus) return _accept(response);
    try {
      return await _cache.confirm(saved);
    } on MovieDataFailure {
      return _fresh();
    }
  }

  Future<List<Movie>> _fresh() async => _accept(await _fetch());

  // Decodes the raw bytes because `response.body` falls back to latin1 when
  // the server omits a charset, which garbles non-ASCII titles.
  Future<List<Movie>> _accept(http.Response response) {
    if (response.statusCode != _okStatus) {
      throw MovieServerFailure(response.statusCode);
    }
    return _cache.accept(
      response.bodyBytes,
      entityTag: EntityTag.parse(_entityTagHeader(response)),
    );
  }

  // Header names are case-insensitive, and not every client lowercases them.
  String? _entityTagHeader(http.Response response) => response.headers.entries
      .where((header) => header.key.toLowerCase() == 'etag')
      .firstOrNull
      ?.value;

  // Catches Exception only: an Error is a programming bug and must surface.
  Future<http.Response> _fetch({String? entityTag}) async {
    final headers = {'If-None-Match': ?entityTag};
    try {
      return await _client.get(_moviesUri, headers: headers).timeout(_timeout);
    } on Exception {
      throw const MovieNetworkFailure();
    }
  }
}
