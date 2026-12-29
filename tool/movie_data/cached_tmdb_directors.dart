import 'dart:io';

import 'answer_cache.dart';
import 'tmdb_directors.dart';

/// Keeps every film's directors, so a rerun asks TMDB nothing twice.
class CachedTmdbDirectors implements TmdbDirectors {
  CachedTmdbDirectors(this._inner, File cache)
    : _answers = AnswerCache(cache, _decode);

  final TmdbDirectors _inner;
  final AnswerCache<List<String>> _answers;

  @override
  Future<List<String>> directorsOf(int id) =>
      _answers.get('$id', () => _inner.directorsOf(id));

  static List<String> _decode(Object? json) => switch (json) {
    final List<Object?> names when names.every((name) => name is String) => [
      ...names.cast<String>(),
    ],
    _ => throw FormatException('Not a list of directors', '$json'),
  };
}
