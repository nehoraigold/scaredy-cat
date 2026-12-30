import 'dart:async';

import 'in_memory_preference_store.dart';

/// An in-memory store that records the text written to [watchedKey], and
/// each removal of it as null. While [holdsCalls] is set, those calls wait
/// for [releaseNewest]. Every other key works as usual.
class WatchedKeyPreferenceStore extends InMemoryPreferenceStore {
  WatchedKeyPreferenceStore(this.watchedKey);

  final String watchedKey;
  final calls = <String?>[];
  bool holdsCalls = false;
  final _held = <Completer<void>>[];

  bool get hasHeldCalls => _held.isNotEmpty;

  /// Finishes the newest held call first, the order that would break a
  /// caller that relied on storage keeping calls in order.
  void releaseNewest() => _held.removeLast().complete();

  @override
  Future<void> writeString(String key, {required String value}) async {
    if (key == watchedKey) await _watch(value);
    return super.writeString(key, value: value);
  }

  @override
  Future<void> remove(String key) async {
    if (key == watchedKey) await _watch(null);
    return super.remove(key);
  }

  Future<void> _watch(String? value) async {
    calls.add(value);
    if (!holdsCalls) return;
    final held = Completer<void>();
    _held.add(held);
    await held.future;
  }
}
