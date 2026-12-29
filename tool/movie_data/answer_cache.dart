import 'dart:convert';
import 'dart:io';

import 'atomic_file.dart';

/// Keeps every answer in one JSON file, so a rerun asks nothing twice.
class AnswerCache<T> {
  AnswerCache(this._file, this._decode);

  final File _file;

  /// Reads one answer back from JSON. Throws [FormatException] if it can't.
  final T Function(Object? json) _decode;
  late final Map<String, T> _answers = _load();

  Future<T> get(String key, Future<T> Function() ask) async {
    if (_answers[key] case final answer?) return answer;
    final answer = await ask();
    _answers[key] = answer;
    AtomicFile.write(_file, jsonEncode(_answers));
    return answer;
  }

  Map<String, T> _load() {
    if (!_file.existsSync()) return {};
    final json = jsonDecode(_file.readAsStringSync());
    if (json is! Map<String, Object?>) {
      throw FormatException('Not a TMDB answers file', _file.path);
    }
    return json.map((key, answer) => MapEntry(key, _decode(answer)));
  }
}
