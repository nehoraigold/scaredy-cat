import 'in_memory_preference_store.dart';

/// An in-memory store that records the key of every read, oldest first.
class ReadRecordingPreferenceStore extends InMemoryPreferenceStore {
  final readKeys = <String>[];

  @override
  Future<bool?> readBool(String key) {
    readKeys.add(key);
    return super.readBool(key);
  }

  @override
  Future<int?> readInt(String key) {
    readKeys.add(key);
    return super.readInt(key);
  }

  @override
  Future<String?> readString(String key) {
    readKeys.add(key);
    return super.readString(key);
  }
}
