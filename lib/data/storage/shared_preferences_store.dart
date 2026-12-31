import 'package:scaredy_cat/data/platform_errors/platform_error_filter.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [PreferenceStore] over the platform's key-value storage. It uses the
/// uncached async API, so every read sees what the platform holds.
///
/// Any [Exception] (including `PlatformException`) is a storage failure, and
/// on web so is a thrown JS value. An [Error] is a bug, so it propagates.
class SharedPreferencesStore implements PreferenceStore {
  SharedPreferencesStore(this._preferences, {required bool isWeb})
    : _errorFilter = PlatformErrorFilter(isWeb: isWeb);

  final SharedPreferencesAsync _preferences;
  final PlatformErrorFilter _errorFilter;

  @override
  Future<bool?> readBool(String key) =>
      _guard(() => _preferences.getBool(key), const PreferenceReadFailure());

  @override
  Future<void> writeBool(String key, {required bool value}) => _guard(
    () => _preferences.setBool(key, value),
    const PreferenceWriteFailure(),
  );

  @override
  Future<int?> readInt(String key) =>
      _guard(() => _preferences.getInt(key), const PreferenceReadFailure());

  @override
  Future<void> writeInt(String key, {required int value}) => _guard(
    () => _preferences.setInt(key, value),
    const PreferenceWriteFailure(),
  );

  @override
  Future<String?> readString(String key) =>
      _guard(() => _preferences.getString(key), const PreferenceReadFailure());

  @override
  Future<void> writeString(String key, {required String value}) => _guard(
    () => _preferences.setString(key, value),
    const PreferenceWriteFailure(),
  );

  @override
  Future<void> remove(String key) =>
      _guard(() => _preferences.remove(key), const PreferenceWriteFailure());

  Future<T> _guard<T>(
    Future<T> Function() call,
    PreferenceStoreFailure failure,
  ) => _errorFilter.guard(call, failure);
}
