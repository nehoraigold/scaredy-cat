import 'dart:async';

import 'package:scaredy_cat/domain/preference_store.dart';

/// A store whose reads and writes wait until the test completes them, like a
/// slow device store.
class PendingPreferenceStore implements PreferenceStore {
  final _reads = <Completer<bool?>>[];
  final _writes = <Completer<void>>[];

  /// Each `writeBool` call so far, oldest first.
  final writtenValues = <(String, bool)>[];

  @override
  Future<bool?> readBool(String key) {
    final read = Completer<bool?>();
    _reads.add(read);
    return read.future;
  }

  @override
  Future<void> writeBool(String key, {required bool value}) {
    writtenValues.add((key, value));
    final write = Completer<void>();
    _writes.add(write);
    return write.future;
  }

  /// Completes the oldest pending read with [value].
  void completeRead(bool? value) => _reads.removeAt(0).complete(value);

  /// Completes the oldest pending write.
  void completeWrite() => _writes.removeAt(0).complete();
}
