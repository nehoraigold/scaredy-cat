import 'dart:convert';
import 'dart:io';

import 'atomic_file.dart';
import 'tmdb_candidate.dart';
import 'tmdb_search.dart';

/// Keeps every TMDB answer in one file, so a rerun asks TMDB nothing twice.
class CachedTmdbSearch implements TmdbSearch {
  CachedTmdbSearch(this._inner, this._cache);

  final TmdbSearch _inner;
  final File _cache;
  late final Map<String, List<TmdbCandidate>> _answers = _load();

  @override
  Future<List<TmdbCandidate>> search(String title, {String? year}) async {
    final key = jsonEncode([title, year]);
    if (_answers[key] case final answer?) return answer;
    final answer = await _inner.search(title, year: year);
    _answers[key] = answer;
    AtomicFile.write(_cache, jsonEncode(_answers));
    return answer;
  }

  Map<String, List<TmdbCandidate>> _load() {
    if (!_cache.existsSync()) return {};
    final json = jsonDecode(_cache.readAsStringSync());
    if (json is! Map<String, Object?>) {
      throw FormatException('Not a TMDB answers file', _cache.path);
    }
    return json.map(
      (key, answer) => switch (answer) {
        final List<Object?> candidates => MapEntry(key, [
          for (final candidate in candidates) TmdbCandidate.fromJson(candidate),
        ]),
        _ => throw FormatException('Not a TMDB answer list', key),
      },
    );
  }
}
