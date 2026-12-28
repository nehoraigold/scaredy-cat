import 'package:scaredy_cat/domain/preference_store_failure.dart';

/// Small values kept on the device, so they survive an app restart.
abstract interface class PreferenceStore {
  /// Null when [key] was never written. Throws [PreferenceReadFailure].
  Future<bool?> readBool(String key);

  /// Throws [PreferenceWriteFailure].
  Future<void> writeBool(String key, {required bool value});

  /// Forgets [key], so readBool returns null. Removing a key that was never
  /// written succeeds. Throws [PreferenceWriteFailure].
  Future<void> remove(String key);
}
