import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// How a StoredChoice reads and writes one value type through
/// [PreferenceStore].
final class PreferenceFormat<T extends Object> {
  const PreferenceFormat._(this.read, this.write);

  final Future<T?> Function(PreferenceStore store, String key) read;
  final Future<void> Function(PreferenceStore store, String key, T value) write;

  static const PreferenceFormat<bool> onOff = PreferenceFormat._(
    _readBool,
    _writeBool,
  );

  static const PreferenceFormat<int> wholeNumber = PreferenceFormat._(
    _readInt,
    _writeInt,
  );

  static const PreferenceFormat<String> text = PreferenceFormat._(
    _readString,
    _writeString,
  );

  static Future<bool?> _readBool(PreferenceStore store, String key) =>
      store.readBool(key);

  static Future<void> _writeBool(
    PreferenceStore store,
    String key,
    bool value,
  ) => store.writeBool(key, value: value);

  static Future<int?> _readInt(PreferenceStore store, String key) =>
      store.readInt(key);

  static Future<void> _writeInt(PreferenceStore store, String key, int value) =>
      store.writeInt(key, value: value);

  static Future<String?> _readString(PreferenceStore store, String key) =>
      store.readString(key);

  static Future<void> _writeString(
    PreferenceStore store,
    String key,
    String value,
  ) => store.writeString(key, value: value);
}
