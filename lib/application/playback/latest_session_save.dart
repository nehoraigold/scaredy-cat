import 'dart:async';

import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';

/// Writes and removes the saved session one call at a time, because storage
/// doesn't promise to finish calls in the order they were made. While one
/// runs only the newest request waits, so the last change always wins.
class LatestSessionSave {
  LatestSessionSave(this._store);

  final SavedSessionStore _store;
  Future<void> Function()? _waiting;
  bool _isRunning = false;

  void write(SavedSession session) => _request(() => _store.write(session));

  void remove() => _request(_store.remove);

  void _request(Future<void> Function() save) {
    _waiting = save;
    if (!_isRunning) unawaited(_runWaiting());
  }

  Future<void> _runWaiting() async {
    _isRunning = true;
    try {
      for (var save = _takeWaiting(); save != null; save = _takeWaiting()) {
        await _runSilently(save);
      }
    } finally {
      _isRunning = false;
    }
  }

  Future<void> Function()? _takeWaiting() {
    final save = _waiting;
    _waiting = null;
    return save;
  }

  // The viewer can do nothing about a failed save, the timer doesn't need it,
  // and the next change is saved again.
  Future<void> _runSilently(Future<void> Function() save) async {
    try {
      await save();
    } on SavedSessionWriteFailure {
      return;
    }
  }
}
