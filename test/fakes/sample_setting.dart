import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// A test-only setting holder that follows the #71 contract every real one
/// follows: apply and notify, then write; on a failed write, revert, notify
/// and rethrow; a failed or empty read keeps the default.
class SampleSetting extends ChangeNotifier {
  SampleSetting(this._store, {this.defaultValue = false})
    : _isOn = defaultValue;

  static const key = 'sample_setting';

  final PreferenceStore _store;
  final bool defaultValue;
  bool _isOn;

  bool get isOn => _isOn;

  Future<void> load() async {
    try {
      _apply(await _store.readBool(key) ?? defaultValue);
    } on PreferenceReadFailure {
      _apply(defaultValue);
    }
  }

  Future<void> setOn({required bool value}) async {
    final previous = _isOn;
    _apply(value);
    try {
      await _store.writeBool(key, value: value);
    } on PreferenceWriteFailure {
      _apply(previous);
      rethrow;
    }
  }

  void _apply(bool value) {
    if (_isOn == value) return;
    _isOn = value;
    notifyListeners();
  }
}
