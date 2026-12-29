import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// A platform store whose bool, int and string reads, writes and removes throw [error], as a failing
/// native store or browser storage would.
final class ThrowingSharedPreferences extends InMemorySharedPreferencesAsync {
  ThrowingSharedPreferences(this.error) : super.empty();

  final Object error;

  @override
  Future<bool?> getBool(String key, SharedPreferencesOptions options) =>
      Future.error(error);

  @override
  Future<bool> setBool(
    String key,
    bool value,
    SharedPreferencesOptions options,
  ) => Future.error(error);

  @override
  Future<int?> getInt(String key, SharedPreferencesOptions options) =>
      Future.error(error);

  @override
  Future<bool> setInt(
    String key,
    int value,
    SharedPreferencesOptions options,
  ) => Future.error(error);

  @override
  Future<String?> getString(String key, SharedPreferencesOptions options) =>
      Future.error(error);

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) => Future.error(error);

  // SharedPreferencesAsync.remove clears the one key through this.
  @override
  Future<bool> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) => Future.error(error);
}
