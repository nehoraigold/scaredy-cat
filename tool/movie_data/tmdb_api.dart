import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'tmdb_candidate.dart';
import 'tmdb_failure.dart';
import 'tmdb_search.dart';

/// TMDB's movie search. [_token] is a TMDB API Read Access Token.
class TmdbApi implements TmdbSearch {
  const TmdbApi(this._client, this._token);

  final http.Client _client;
  final String _token;

  static const _host = 'api.themoviedb.org';
  static final _leadingYear = RegExp(r'^\d{4}');

  // The token goes only in a header, so error messages that quote the URL
  // can never leak it.
  @override
  Future<List<TmdbCandidate>> search(String title, {String? year}) async {
    final url = Uri.https(_host, '/3/search/movie', {
      'query': title,
      'year': ?year,
      'include_adult': 'false',
    });
    final http.Response response;
    try {
      response = await _client.get(
        url,
        headers: {HttpHeaders.authorizationHeader: 'Bearer $_token'},
      );
    } on http.ClientException catch (error) {
      throw TmdbFailure('TMDB search failed: ${error.message}');
    }
    if (response.statusCode != HttpStatus.ok) {
      throw TmdbFailure('TMDB search failed: HTTP ${response.statusCode}');
    }
    return _decode(response.bodyBytes);
  }

  static List<TmdbCandidate> _decode(List<int> body) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(body));
    } on FormatException {
      throw const TmdbFailure('TMDB sent malformed JSON');
    }
    return switch (json) {
      {'results': final List<Object?> results} => [
        for (final result in results) _candidate(result),
      ],
      _ => throw const TmdbFailure('TMDB sent no "results" list'),
    };
  }

  static TmdbCandidate _candidate(Object? json) => switch (json) {
    final Map<String, Object?> fields &&
        {'id': final int id, 'title': final String title} =>
      TmdbCandidate(id: id, title: title, year: _year(fields['release_date'])),
    _ => throw const TmdbFailure('TMDB sent a result without an id or title'),
  };

  static String? _year(Object? releaseDate) =>
      releaseDate is String ? _leadingYear.stringMatch(releaseDate) : null;
}
