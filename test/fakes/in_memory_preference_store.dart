import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// Keeps preferences in a map that starts with those an earlier run saved.
/// [failReads] and [failWrites] make the matching calls throw, as a broken
/// device store would, and [failingReads] only the reads of its keys.
class InMemoryPreferenceStore implements PreferenceStore {
  InMemoryPreferenceStore([Map<String, Object> saved = const {}])
    : _values = {...saved};

  final Map<String, Object> _values;
  bool failReads = false;
  final failingReads = <String>{};
  bool failWrites = false;

  @override
  Future<bool?> readBool(String key) => _read<bool>(key);

  @override
  Future<void> writeBool(String key, {required bool value}) =>
      _write(key, value);

  @override
  Future<int?> readInt(String key) => _read<int>(key);

  @override
  Future<void> writeInt(String key, {required int value}) => _write(key, value);

  @override
  Future<String?> readString(String key) => _read<String>(key);

  @override
  Future<void> writeString(String key, {required String value}) =>
      _write(key, value);

  @override
  Future<void> remove(String key) async {
    if (failWrites) throw const PreferenceWriteFailure();
    _values.remove(key);
  }

  /// Whether [key] holds a value, as distinct from holding none.
  bool containsKey(String key) => _values.containsKey(key);

  Future<T?> _read<T>(String key) async {
    if (failReads || failingReads.contains(key)) {
      throw const PreferenceReadFailure();
    }
    return _values[key] as T?;
  }

  Future<void> _write(String key, Object value) async {
    if (failWrites) throw const PreferenceWriteFailure();
    _values[key] = value;
  }
}
