import 'dart:convert';
import 'dart:io';

import 'answer_cache.dart';
import 'tmdb_candidate.dart';
import 'tmdb_search.dart';

/// Keeps every TMDB search answer, so a rerun asks TMDB nothing twice.
class CachedTmdbSearch implements TmdbSearch {
  CachedTmdbSearch(this._inner, File cache)
    : _answers = AnswerCache(cache, _decode);

  final TmdbSearch _inner;
  final AnswerCache<List<TmdbCandidate>> _answers;

  @override
  Future<List<TmdbCandidate>> search(String title, {String? year}) => _answers
      .get(jsonEncode([title, year]), () => _inner.search(title, year: year));

  static List<TmdbCandidate> _decode(Object? json) => switch (json) {
    final List<Object?> candidates => [
      for (final candidate in candidates) TmdbCandidate.fromJson(candidate),
    ],
    _ => throw FormatException('Not a TMDB answer list', '$json'),
  };
}
