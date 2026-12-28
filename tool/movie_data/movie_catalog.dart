import 'dart:convert';

import 'package:scaredy_cat/data/movie_json_decoder.dart';

import 'title_text.dart';

/// The bundled movie list, `assets/movies.json`, sorted by title because the
/// app lists movies in file order.
class MovieCatalog {
  const MovieCatalog(this.movies);

  factory MovieCatalog.parse(String source) => switch (jsonDecode(source)) {
    {MovieJsonDecoder.listKey: final List<Object?> movies} => MovieCatalog(
      movies.cast<Map<String, Object?>>(),
    ),
    _ => throw const FormatException(
      'The movie data must be an object with a "movies" array',
    ),
  };

  final List<Map<String, Object?>> movies;

  static const _encoder = JsonEncoder.withIndent('  ');

  /// Adds [movie], replacing an entry with the same id.
  MovieCatalog add(Map<String, Object?> movie) => MovieCatalog(
    [...movies.where((it) => it['id'] != movie['id']), movie]
      ..sort((a, b) => _sortKey(a).compareTo(_sortKey(b))),
  );

  String render() =>
      '${_encoder.convert({MovieJsonDecoder.listKey: movies})}\n';

  static String _sortKey(Map<String, Object?> movie) =>
      '${TitleText.withoutArticle('${movie['title']}')} ${movie['year']}';
}
