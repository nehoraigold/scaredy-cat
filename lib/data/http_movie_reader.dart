import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/movie_api_v1.dart';
import 'package:scaredy_cat/data/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';

class HttpMovieReader implements MovieReader {
  HttpMovieReader({
    required this._client,
    required this._decoder,
    required Uri baseUri,
    this._timeout = _defaultTimeout,
  }) : _moviesUri = baseUri.resolve(MovieApiV1.moviesPath);

  static const _defaultTimeout = Duration(seconds: 10);
  static const _successStatus = 200;

  final http.Client _client;
  final MovieListDecoder _decoder;
  final Uri _moviesUri;
  final Duration _timeout;

  @override
  Future<List<Movie>> readAll() async {
    final response = await _fetch();
    _ensureSuccess(response);
    // Decodes the raw bytes because `response.body` falls back to latin1 when
    // the server omits a charset, which garbles non-ASCII titles.
    return _decoder.decode(response.bodyBytes);
  }

  // Catches Exception only: an Error is a programming bug and must surface.
  Future<http.Response> _fetch() async {
    try {
      return await _client.get(_moviesUri).timeout(_timeout);
    } on Exception {
      throw const MovieNetworkFailure();
    }
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode != _successStatus) {
      throw MovieServerFailure(response.statusCode);
    }
  }
}
