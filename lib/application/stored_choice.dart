import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

/// An on/off setting saved through [PreferenceStore] under its key. It
/// applies a choice at once and saves it after, so the UI never waits on
/// storage.
abstract class StoredChoice extends ChangeNotifier {
  StoredChoice(this._store, {required String key}) : _key = key;

  final PreferenceStore _store;
  final String _key;
  bool? _choice;

  // Counts calls to choose, so a load or a failed save that finishes late
  // can tell that a newer choice was made and leave it alone.
  int _choiceCount = 0;

  /// The user's saved choice. Null until they choose, or when the read
  /// failed.
  bool? get choice => _choice;

  /// Reads the stored choice. A [PreferenceReadFailure] or no value keeps
  /// null, and a choice made while reading wins over the stored one.
  Future<void> load() async {
    final countAtStart = _choiceCount;
    try {
      final stored = await _store.readBool(_key);
      if (_choiceCount == countAtStart) _apply(stored);
    } on PreferenceReadFailure {
      return;
    }
  }

  /// Applies and notifies, then writes. On a [PreferenceWriteFailure] it
  /// reverts, unless a newer choice has started, notifies and rethrows.
  Future<void> choose({required bool value}) async {
    final previous = _choice;
    final count = ++_choiceCount;
    _apply(value);
    try {
      await _store.writeBool(_key, value: value);
    } on PreferenceWriteFailure {
      if (_choiceCount == count) _apply(previous);
      rethrow;
    }
  }

  void _apply(bool? choice) {
    if (_choice == choice) return;
    _choice = choice;
    notifyListeners();
  }
}
