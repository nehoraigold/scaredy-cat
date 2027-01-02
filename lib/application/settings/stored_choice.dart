import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/saved_setting.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// A setting saved through [PreferenceStore] under its key, in its
/// [PreferenceFormat]: a value, or no choice, which is stored as no value. It
/// applies a choice at once and saves it after, so the UI never waits on
/// storage.
abstract class StoredChoice<T extends Object> extends ChangeNotifier
    implements SavedSetting {
  StoredChoice(
    this._store, {
    required this._key,
    required this._format,
    this._choiceWhenUnknown,
  });

  final PreferenceStore _store;
  final String _key;
  final PreferenceFormat<T> _format;

  /// The [choice] once a read or a save has failed and nothing has told what
  /// is stored. Null counts as never chosen.
  final T? _choiceWhenUnknown;
  T? _choice;
  Future<void>? _loading;
  void Function()? _onSaved;

  /// What the last read or save to succeed says is stored. Null until one has.
  ({T? value})? _saved;

  /// Whether a choice made in this run applies, rather than the stored one.
  bool _isChosen = false;

  // Counts calls to choose and keep, so a failed save that finishes late can
  // tell that a newer choice was made and leave it alone.
  int _choiceCount = 0;

  @override
  String get name => _key;

  @override
  set onSaved(void Function() listener) => _onSaved = listener;

  /// The choice that applies. Null when the user hasn't chosen, when they
  /// chose to follow the default, or until the stored choice is read. After a
  /// failure that leaves the stored choice unknown, it is the setting's
  /// choiceWhenUnknown.
  T? get choice => _choice;

  /// Reads the stored choice once: later calls complete with the first. A
  /// choice made in this run wins over the stored one, unless saving it has
  /// failed.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    await _readSaved();
    _followSaved();
  }

  Future<void> _readSaved() async {
    try {
      final stored = await _format.read(_store, _key);
      // A save that finished during the read is newer than what it returns.
      _saved ??= (value: stored);
    } on PreferenceReadFailure {
      return;
    }
  }

  /// Applies and notifies, then saves: a value is written, and null removes
  /// the key. On a [PreferenceWriteFailure] it rethrows and, unless a newer
  /// choice has started, goes back to what is known to be stored.
  Future<void> choose({required T? value}) async {
    final count = _applyChosen(value);
    try {
      await _save(value);
    } on PreferenceWriteFailure {
      if (_choiceCount == count) {
        _isChosen = false;
        _followSaved();
      }
      rethrow;
    }
    _onSaved?.call();
  }

  /// [choose] for a choice that isn't a setting: when saving fails, [value]
  /// still applies until the app closes, and nothing is thrown.
  @protected
  Future<void> keep(T value) async {
    _applyChosen(value);
    try {
      await _save(value);
    } on PreferenceWriteFailure {
      return;
    }
  }

  /// Returns the number of this choice.
  int _applyChosen(T? value) {
    final count = ++_choiceCount;
    _isChosen = true;
    _apply(value);
    return count;
  }

  Future<void> _save(T? value) async {
    await (value == null
        ? _store.remove(_key)
        : _format.write(_store, _key, value));
    _saved = (value: value);
    _followSaved();
  }

  void _followSaved() {
    if (_isChosen) return;
    final saved = _saved;
    _apply(saved == null ? _choiceWhenUnknown : saved.value);
  }

  void _apply(T? choice) {
    if (_choice == choice) return;
    _choice = choice;
    notifyListeners();
  }
}
