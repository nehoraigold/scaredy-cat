import 'package:scaredy_cat/application/storage/latest_save.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// The time before which no crash is sent: when Crash reports was last known
/// to be off. The system hands over a crash whenever it likes, so the switch
/// alone can't tell whether it was on when the crash happened.
class CrashCutoff {
  CrashCutoff(this._store, {this._now = DateTime.now});

  static const key = 'crash_reports_since';

  final PreferenceStore _store;
  final DateTime Function() _now;
  final _save = LatestSave();

  /// In microseconds since the epoch. Null allows every crash.
  int? _since;

  /// Whether memory has replaced whatever an earlier run saved.
  bool _isCurrent = false;

  /// Brings back the cutoff an earlier run saved. Call it before [allows]. A
  /// [moveToNow] before or during it wins. A failed read counts as now.
  Future<void> load() async {
    if (_isCurrent) return;
    final saved = await _read();
    if (_isCurrent) return;
    _isCurrent = true;
    _since = saved;
  }

  /// Rules out every crash until now, in later runs too.
  void moveToNow() {
    final now = _currentTime;
    _isCurrent = true;
    _since = now;
    _save.request(() => _write(now));
  }

  bool allows(NativeCrash crash) {
    final since = _since;
    return since == null || crash.notBefore.microsecondsSinceEpoch >= since;
  }

  int get _currentTime => _now().microsecondsSinceEpoch;

  Future<int?> _read() async {
    try {
      return await _store.readInt(key);
    } on PreferenceReadFailure {
      return _currentTime;
    }
  }

  // A lost save isn't reported, because a report must not cause another.
  Future<void> _write(int since) async {
    try {
      await _store.writeInt(key, value: since);
    } on PreferenceWriteFailure {
      return;
    }
  }
}
