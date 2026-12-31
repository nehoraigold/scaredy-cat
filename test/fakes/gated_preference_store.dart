import 'dart:async';

import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// A store whose calls finish only when the test says so, to order a slow
/// read or write against later calls. Each call waits in [pendingReads] or
/// [pendingWrites] until the test completes it. A remove counts as a write,
/// recorded in [written] as null.
class GatedPreferenceStore implements PreferenceStore {
  final pendingReads = <Completer<Object?>>[];
  final pendingWrites = <Completer<void>>[];
  final written = <Object?>[];

  @override
  Future<bool?> readBool(String key) => _pendingRead<bool>();

  @override
  Future<void> writeBool(String key, {required bool value}) =>
      _pendingWrite(value);

  @override
  Future<int?> readInt(String key) => _pendingRead<int>();

  @override
  Future<void> writeInt(String key, {required int value}) =>
      _pendingWrite(value);

  @override
  Future<String?> readString(String key) => _pendingRead<String>();

  @override
  Future<void> writeString(String key, {required String value}) =>
      _pendingWrite(value);

  @override
  Future<void> remove(String key) => _pendingWrite(null);

  Future<T?> _pendingRead<T>() async {
    final read = Completer<Object?>();
    pendingReads.add(read);
    return await read.future as T?;
  }

  Future<void> _pendingWrite(Object? value) {
    written.add(value);
    final write = Completer<void>();
    pendingWrites.add(write);
    return write.future;
  }

  /// Fails the write at [index], as a broken device store would.
  void failWrite(int index) =>
      pendingWrites[index].completeError(const PreferenceWriteFailure());
}
