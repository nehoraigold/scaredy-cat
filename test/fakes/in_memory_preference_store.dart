import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

/// Keeps preferences in a map. [failReads] and [failWrites] make the matching
/// calls throw, as a broken device store would.
class InMemoryPreferenceStore implements PreferenceStore {
  final _values = <String, bool>{};
  bool failReads = false;
  bool failWrites = false;

  @override
  Future<bool?> readBool(String key) async {
    if (failReads) throw const PreferenceReadFailure();
    return _values[key];
  }

  @override
  Future<void> writeBool(String key, {required bool value}) async {
    if (failWrites) throw const PreferenceWriteFailure();
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    if (failWrites) throw const PreferenceWriteFailure();
    _values.remove(key);
  }

  /// Whether [key] holds a value, as distinct from holding none.
  bool containsKey(String key) => _values.containsKey(key);
}
