import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [PreferenceStore] over the platform's key-value storage. It uses the
/// uncached async API, so every read sees what the platform holds.
///
/// `on Exception` covers `PlatformException` too. Anything that isn't an
/// [Exception] is a bug, so it propagates.
class SharedPreferencesStore implements PreferenceStore {
  const SharedPreferencesStore(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool?> readBool(String key) async {
    try {
      return await _preferences.getBool(key);
    } on Exception {
      throw const PreferenceReadFailure();
    }
  }

  @override
  Future<void> writeBool(String key, {required bool value}) async {
    try {
      await _preferences.setBool(key, value);
    } on Exception {
      throw const PreferenceWriteFailure();
    }
  }
}
