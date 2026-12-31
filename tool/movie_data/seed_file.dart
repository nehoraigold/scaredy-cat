import 'dart:convert';

import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';

import 'movie_catalog.dart';

/// The backend's seed file: the films, sorted as the app lists them, and the
/// source they came from.
class SeedFile {
  const SeedFile(this.movies);

  final List<Map<String, Object?>> movies;

  static const source = {
    'id': 'wheresthejump',
    'name': "Where's the Jump?",
    'url': 'https://wheresthejump.com/',
  };

  static const _encoder = JsonEncoder.withIndent('  ');

  String render() {
    final seed = {
      'source': source,
      MovieJsonDecoder.listKey: MovieCatalog.sorted(movies).movies,
    };
    return '${_encoder.convert(seed)}\n';
  }
}
