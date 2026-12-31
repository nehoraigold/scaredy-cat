import 'dart:async';

import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';

/// Keeps the session in memory and records every write, and every removal as
/// null. While [holdsCalls] is set, each call changes [saved] and finishes
/// only when the test calls [release] or [fail].
class FakeSavedSessionStore implements SavedSessionStore {
  final calls = <SavedSession?>[];
  SavedSession? saved;
  bool holdsCalls = false;
  final _held = <Completer<void>>[];

  int get removalCount => calls.where((call) => call == null).length;

  /// Finishes the held call at [index], oldest first.
  void release(int index) => _held[index].complete();

  /// Fails the held call at [index], as a broken device store would.
  void fail(int index) =>
      _held[index].completeError(const SavedSessionWriteFailure());

  @override
  Future<SavedSession?> read() async => saved;

  @override
  Future<void> write(SavedSession session) => _call(session);

  @override
  Future<void> remove() => _call(null);

  Future<void> _call(SavedSession? session) async {
    calls.add(session);
    if (holdsCalls) {
      final held = Completer<void>();
      _held.add(held);
      await held.future;
    }
    saved = session;
  }
}
