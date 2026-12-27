import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';

/// Holds and persists the spoiler-free setting, and exposes the visibility
/// policy it selects. Spoiler-free until a stored value says otherwise.
class ScareVisibilitySettings extends ChangeNotifier {
  ScareVisibilitySettings(this._store);

  static const spoilerFreeKey = 'spoiler_free';
  static const _defaultIsSpoilerFree = true;

  final PreferenceStore _store;
  bool _isSpoilerFree = _defaultIsSpoilerFree;

  bool get isSpoilerFree => _isSpoilerFree;

  ScareVisibilityPolicy get policy =>
      ScareVisibilityPolicy.preset(isSpoilerFree: _isSpoilerFree);

  /// A missing or unreadable value keeps the default, since nothing was lost.
  Future<void> load() async {
    try {
      _apply(await _store.readBool(spoilerFreeKey) ?? _defaultIsSpoilerFree);
    } on PreferenceReadFailure {
      _apply(_defaultIsSpoilerFree);
    }
  }

  /// Applies [value] at once, then saves it. A failed save restores the
  /// previous value and rethrows the [PreferenceWriteFailure].
  Future<void> setSpoilerFree({required bool value}) async {
    final previous = _isSpoilerFree;
    _apply(value);
    try {
      await _store.writeBool(spoilerFreeKey, value: value);
    } on PreferenceWriteFailure {
      _apply(previous);
      rethrow;
    }
  }

  void _apply(bool isSpoilerFree) {
    if (_isSpoilerFree == isSpoilerFree) return;
    _isSpoilerFree = isSpoilerFree;
    notifyListeners();
  }
}
