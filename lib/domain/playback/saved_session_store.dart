import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';

/// Keeps the running session on the device.
abstract interface class SavedSessionStore {
  /// Null when nothing usable is saved. Throws only
  /// [SavedSessionReadFailure].
  Future<SavedSession?> read();

  /// Replaces what was saved. Throws only [SavedSessionWriteFailure].
  Future<void> write(SavedSession session);

  /// Succeeds when nothing is saved. Throws only [SavedSessionWriteFailure].
  Future<void> remove();
}
