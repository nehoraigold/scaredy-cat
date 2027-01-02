import 'dart:async';

import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import 'in_memory_preference_store.dart';

/// An in-memory store whose writes of [heldKey] wait until [failHeld], so a
/// test can act while only that choice is being saved. Later ones work again.
class HeldWritePreferenceStore extends InMemoryPreferenceStore {
  HeldWritePreferenceStore(this.heldKey, [super.saved]);

  final String heldKey;
  final _failure = Completer<void>();

  void failHeld() => _failure.complete();

  @override
  Future<void> writeBool(String key, {required bool value}) async {
    if (key == heldKey && !_failure.isCompleted) {
      await _failure.future;
      throw const PreferenceWriteFailure();
    }
    return super.writeBool(key, value: value);
  }
}
