import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/data/playback/saved_session_codec.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// [SavedSessionStore] as one JSON string in the [PreferenceStore]. A saved
/// session that doesn't decode is reported and counts as nothing saved.
class PreferenceSavedSessionStore implements SavedSessionStore {
  const PreferenceSavedSessionStore(this._preferences);

  static const key = 'running_session';
  static const _codec = SavedSessionCodec();

  final PreferenceStore _preferences;

  @override
  Future<SavedSession?> read() async {
    try {
      final text = await _preferences.readString(key);
      return text == null ? null : _codec.decode(text);
    } on PreferenceReadFailure {
      throw const SavedSessionReadFailure();
    } on FormatException catch (error, stack) {
      reportPlatformFailure(
        error,
        stack,
        library: 'session storage',
        action: 'reading the saved session',
      );
      return null;
    }
  }

  @override
  Future<void> write(SavedSession session) => _guardWrite(
    () => _preferences.writeString(key, value: _codec.encode(session)),
  );

  @override
  Future<void> remove() => _guardWrite(() => _preferences.remove(key));

  Future<void> _guardWrite(Future<void> Function() call) async {
    try {
      await call();
    } on PreferenceWriteFailure {
      throw const SavedSessionWriteFailure();
    }
  }
}
