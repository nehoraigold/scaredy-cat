import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// Small values kept on the device, so they survive an app restart.
abstract interface class PreferenceStore {
  /// Null when [key] was never written. Throws [PreferenceReadFailure].
  Future<bool?> readBool(String key);

  /// Throws [PreferenceWriteFailure].
  Future<void> writeBool(String key, {required bool value});

  /// Null when [key] was never written. Throws [PreferenceReadFailure].
  Future<int?> readInt(String key);

  /// Throws [PreferenceWriteFailure].
  Future<void> writeInt(String key, {required int value});

  /// Null when [key] was never written. Throws [PreferenceReadFailure].
  Future<String?> readString(String key);

  /// Throws [PreferenceWriteFailure].
  Future<void> writeString(String key, {required String value});

  /// Forgets [key], so a read returns null. Removing a key that was never
  /// written succeeds. Throws [PreferenceWriteFailure].
  Future<void> remove(String key);
}
