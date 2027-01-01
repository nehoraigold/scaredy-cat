import 'dart:async';

import 'in_memory_preference_store.dart';

/// An in-memory store that holds back the reads of [heldKey] until
/// [release], so a test can act while only that setting is still unknown.
class HeldReadPreferenceStore extends InMemoryPreferenceStore {
  HeldReadPreferenceStore(this.heldKey, [super.saved]);

  final String heldKey;
  final _released = Completer<void>();

  void release() => _released.complete();

  @override
  Future<bool?> readBool(String key) async {
    await _wait(key);
    return super.readBool(key);
  }

  @override
  Future<int?> readInt(String key) async {
    await _wait(key);
    return super.readInt(key);
  }

  Future<void> _wait(String key) async {
    if (key == heldKey) await _released.future;
  }
}
