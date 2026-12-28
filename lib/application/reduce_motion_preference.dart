import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

/// The user's in-app Reduce motion choice. It never reads the phone's value:
/// that is UI data, which the root override passes through while [choice] is
/// null.
class ReduceMotionPreference extends ChangeNotifier {
  ReduceMotionPreference(this._store);

  static const String key = 'reduce_motion';

  final PreferenceStore _store;
  bool? _choice;

  // Counts calls to choose, so a load or a failed save that finishes late
  // can tell that a newer choice was made and leave it alone.
  int _choiceCount = 0;

  /// The user's saved choice. Null until they choose, meaning "follow the
  /// phone".
  bool? get choice => _choice;

  /// Reads the stored choice. A [PreferenceReadFailure] or no value keeps
  /// null, and a choice made while reading wins over the stored one.
  Future<void> load() async {
    final countAtStart = _choiceCount;
    try {
      final stored = await _store.readBool(key);
      if (_choiceCount == countAtStart) _apply(stored);
    } on PreferenceReadFailure {
      return;
    }
  }

  /// Applies and notifies, then writes. On a [PreferenceWriteFailure] it
  /// reverts, unless a newer choice has started, notifies and rethrows.
  Future<void> choose({required bool reduced}) async {
    final previous = _choice;
    final count = ++_choiceCount;
    _apply(reduced);
    try {
      await _store.writeBool(key, value: reduced);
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
