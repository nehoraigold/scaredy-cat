import 'package:scaredy_cat/application/storage/latest_save.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';

/// Writes and removes the saved session, so that the last change always wins.
class LatestSessionSave {
  LatestSessionSave(this._store);

  final SavedSessionStore _store;
  final _latest = LatestSave();

  void write(SavedSession session) => _request(() => _store.write(session));

  void remove() => _request(_store.remove);

  void _request(Future<void> Function() save) =>
      _latest.request(() => _runSilently(save));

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
