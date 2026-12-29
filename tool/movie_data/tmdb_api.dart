import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'tmdb_candidate.dart';
import 'tmdb_directors.dart';
import 'tmdb_failure.dart';
import 'tmdb_search.dart';

/// TMDB's movie search and credits. [_token] is a TMDB API Read Access Token.
class TmdbApi implements TmdbSearch, TmdbDirectors {
  const TmdbApi(this._client, this._token);

  final http.Client _client;
  final String _token;

  static const _host = 'api.themoviedb.org';
  static final _leadingYear = RegExp(r'^\d{4}');

  @override
  Future<List<TmdbCandidate>> search(String title, {String? year}) async {
    final json = await _get('/3/search/movie', {
      'query': title,
      'year': ?year,
      'include_adult': 'false',
    });
    return switch (json) {
      {'results': final List<Object?> results} => [
        for (final result in results) _candidate(result),
      ],
      _ => throw const TmdbFailure('TMDB sent no "results" list'),
    };
  }

  @override
  Future<List<String>> directorsOf(int id) async => switch (await _get(
    '/3/movie/$id/credits',
  )) {
    {'crew': final List<Object?> crew} => [
      for (final member in crew)
        if (member case {'job': 'Director', 'name': final String name}) name,
    ],
    _ => throw const TmdbFailure('TMDB sent no "crew" list'),
  };

  // The token goes only in a header, so error messages that quote the URL
  // can never leak it.
  Future<Object?> _get(String path, [Map<String, String>? query]) async {
    final http.Response response;
    try {
      response = await _client.get(
        Uri.https(_host, path, query),
        headers: {HttpHeaders.authorizationHeader: 'Bearer $_token'},
      );
    } on http.ClientException catch (error) {
      throw TmdbFailure('TMDB request failed: ${error.message}');
    }
    if (response.statusCode != HttpStatus.ok) {
      throw TmdbFailure('TMDB request failed: HTTP ${response.statusCode}');
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const TmdbFailure('TMDB sent malformed JSON');
    }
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
