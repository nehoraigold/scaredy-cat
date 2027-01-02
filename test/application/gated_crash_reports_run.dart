import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import 'crash_reports_rig.dart';

/// One run of crash reporting whose read and saves of the switch end only
/// when the test says so.
class GatedCrashReportsRun {
  GatedCrashReportsRun() {
    _rig = CrashReportsRig(_store);
  }

  final _store = GatedPreferenceStore();
  late final CrashReportsRig _rig;
  final _crashTimes = <String, DateTime>{};

  bool get isOn => _rig.preference.isOn;

  /// The names of everything sent, oldest first.
  List<String> get sent => [
    for (final names in _rig.sender.sentNames) ...names,
  ];

  void tap({required bool on}) => _rig.preference.choose(value: on).ignore();

  Future<void> endRead({required bool? stored}) {
    _store.pendingReads.first.complete(stored);
    return pumpEventQueue();
  }

  Future<void> failRead() {
    _store.pendingReads.first.completeError(const PreferenceReadFailure());
    return pumpEventQueue();
  }

  /// Saves the tap at [index], oldest first.
  Future<void> saveTap(int index) {
    _store.pendingWrites[_switchWrites[index]].complete();
    return pumpEventQueue();
  }

  Future<void> failTap(int index) {
    _store.failWrite(_switchWrites[index]);
    return pumpEventQueue();
  }

  /// Raises an error named after [moment], and notes a crash at the same time
  /// for [handOverCrashes].
  Future<void> failAt(String moment) async {
    const apart = Duration(minutes: 1);
    _rig.wallClock.advance(apart);
    _crashTimes['$moment crash'] = _rig.wallClock.current;
    await _rig.raise('$moment error');
    _rig.wallClock.advance(apart);
  }

  /// Hands over every crash so far, late, as the system may.
  Future<void> handOverCrashes() async {
    for (final MapEntry(key: name, value: time) in _crashTimes.entries) {
      await _rig.crash(name, notBefore: time);
    }
  }

  // The queue saves text and the crash cutoff a number.
  List<int> get _switchWrites => [
    for (final (index, value) in _store.written.indexed)
      if (value is bool) index,
  ];
}
