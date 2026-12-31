import 'dart:convert';

import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';
import 'package:scaredy_cat/domain/movies/title_text.dart';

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

  /// [movies] in the app's order: by title, ignoring a leading article.
  factory MovieCatalog.sorted(List<Map<String, Object?>> movies) =>
      MovieCatalog(
        [...movies]..sort((a, b) => _sortKey(a).compareTo(_sortKey(b))),
      );

  final List<Map<String, Object?>> movies;

  static const _encoder = JsonEncoder.withIndent('  ');

  /// Adds [movie], replacing an entry with the same id.
  MovieCatalog add(Map<String, Object?> movie) => MovieCatalog.sorted([
    ...movies.where((it) => it['id'] != movie['id']),
    movie,
  ]);

  String render() =>
      '${_encoder.convert({MovieJsonDecoder.listKey: movies})}\n';

  static String _sortKey(Map<String, Object?> movie) =>
      '${TitleText.withoutArticle('${movie['title']}')} ${movie['year']}';
}
