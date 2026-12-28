import 'dart:async';

import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

/// A store whose calls finish only when the test says so, to order a slow
/// read or write against later calls. Each call waits in [pendingReads] or
/// [pendingWrites] until the test completes it. A remove counts as a write,
/// recorded in [written] as null.
class GatedPreferenceStore implements PreferenceStore {
  final pendingReads = <Completer<bool?>>[];
  final pendingWrites = <Completer<void>>[];
  final written = <bool?>[];

  @override
  Future<bool?> readBool(String key) {
    final read = Completer<bool?>();
    pendingReads.add(read);
    return read.future;
  }

  @override
  Future<void> writeBool(String key, {required bool value}) =>
      _pendingWrite(value);

  @override
  Future<void> remove(String key) => _pendingWrite(null);

  Future<void> _pendingWrite(bool? value) {
    written.add(value);
    final write = Completer<void>();
    pendingWrites.add(write);
    return write.future;
  }

  /// Fails the write at [index], as a broken device store would.
  void failWrite(int index) =>
      pendingWrites[index].completeError(const PreferenceWriteFailure());
}
