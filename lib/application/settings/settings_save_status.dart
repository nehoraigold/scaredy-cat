import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// Whether the last settings change failed to save. It covers every setting
/// together and keeps only the outcome of the last save to finish.
class SettingsSaveStatus extends ChangeNotifier {
  bool _hasFailed = false;

  bool get hasFailed => _hasFailed;

  /// Runs [save] and records whether it threw a [PreferenceStoreFailure].
  /// Never throws that failure itself.
  Future<void> save(Future<void> Function() save) async {
    try {
      await save();
      _setHasFailed(false);
    } on PreferenceStoreFailure {
      _setHasFailed(true);
    }
  }

  /// Forgets an earlier failure, so a newly opened area screen doesn't show
  /// a stale error. Notifies only if a failure was recorded.
  void clear() => _setHasFailed(false);

  void _setHasFailed(bool hasFailed) {
    if (_hasFailed == hasFailed) return;
    _hasFailed = hasFailed;
    notifyListeners();
  }
}
