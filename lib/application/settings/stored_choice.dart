import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// A setting saved through [PreferenceStore] under its key, in its
/// [PreferenceFormat]: a value, or no choice, which is stored as no value. It
/// applies a choice at once and saves it after, so the UI never waits on
/// storage.
abstract class StoredChoice<T extends Object> extends ChangeNotifier {
  StoredChoice(this._store, {required this._key, required this._format});

  final PreferenceStore _store;
  final String _key;
  final PreferenceFormat<T> _format;
  T? _choice;
  Future<void>? _loading;

  // Counts calls to choose and keep, so a load or a failed save that finishes late
  // can tell that a newer choice was made and leave it alone.
  int _choiceCount = 0;

  /// The user's saved choice. Null when they haven't chosen, when they chose
  /// to follow the default, or when the read failed.
  T? get choice => _choice;

  /// Reads the stored choice once: later calls complete with the first. A
  /// [PreferenceReadFailure] or no value keeps null, and a choice made while
  /// reading wins over the stored one.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final countAtStart = _choiceCount;
    try {
      final stored = await _format.read(_store, _key);
      if (_choiceCount == countAtStart) _apply(stored);
    } on PreferenceReadFailure {
      onReadFailed();
    }
  }

  /// Called when the stored choice can't be read. A setting overrides it only
  /// if that must not count as never chosen.
  @protected
  void onReadFailed() {}

  /// Applies and notifies, then saves: a value is written, and null removes
  /// the key. On a [PreferenceWriteFailure] it reverts, unless a newer choice
  /// has started, notifies and rethrows.
  Future<void> choose({required T? value}) async {
    final previous = _choice;
    final count = ++_choiceCount;
    _apply(value);
    try {
      await _save(value);
    } on PreferenceWriteFailure {
      if (_choiceCount == count) _apply(previous);
      rethrow;
    }
  }

  /// [choose] for a choice that isn't a setting: when saving fails, [value]
  /// still applies until the app closes, and nothing is thrown.
  @protected
  Future<void> keep(T value) async {
    _choiceCount++;
    _apply(value);
    try {
      await _save(value);
    } on PreferenceWriteFailure {
      return;
    }
  }

  Future<void> _save(T? value) =>
      value == null ? _store.remove(_key) : _format.write(_store, _key, value);

  void _apply(T? choice) {
    if (_choice == choice) return;
    _choice = choice;
    notifyListeners();
  }
}
