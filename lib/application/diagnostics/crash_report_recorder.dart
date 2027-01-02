import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/diagnostics/crash_cutoff.dart';
import 'package:scaredy_cat/application/diagnostics/report_queue.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/error_source.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';

/// Queues this run's errors and earlier runs' crashes while Crash reports is
/// on. It alone decides that, so the queue and the delivery never read the
/// switch. Until the saved choice is known, it holds the errors in memory.
class CrashReportRecorder {
  CrashReportRecorder({
    required this._source,
    required this._crashes,
    required this._isOn,
    required this._choiceLoaded,
    required this._cutoff,
    required this._queue,
  }) : _wasOn = _isOn.value {
    _isOn.addListener(_followSwitch);
    _source.onReport = _record;
    unawaited(_start());
  }

  /// Bounds an error on every frame, and any loop of failing reports.
  static const maxReportsPerRun = 20;

  final ErrorSource _source;
  final NativeCrashSource _crashes;
  final ValueListenable<bool> _isOn;

  /// Until it completes, [_isOn] may not be what the user chose.
  final Future<void> _choiceLoaded;
  final CrashCutoff _cutoff;
  final ReportQueue _queue;
  final _recorded = <String>{};
  final _held = <DiagnosticReport>[];
  bool _wasOn;
  bool _isReady = false;
  bool _isDisposed = false;

  Future<void> _start() async {
    await _choiceLoaded;
    if (_isDisposed) return;
    final isOn = _isOn.value;
    // Clearing at every launch while off also finishes a delete that failed
    // in an earlier run.
    isOn ? await _queue.load() : _queue.clear();
    if (_isDisposed) return;
    _releaseHeld();
    isOn ? await _cutoff.load() : _cutoff.moveToNow();
    if (_isDisposed) return;
    // Even while off, to use up the crashes that would otherwise come later.
    _crashes.onCrash = _recordCrash;
  }

  void _releaseHeld() {
    _isReady = true;
    _held.forEach(_queue.add);
    _held.clear();
  }

  void _recordCrash(NativeCrash crash) {
    if (_cutoff.allows(crash)) _record(crash.report);
  }

  void _record(DiagnosticReport report) {
    if (!_isOn.value || _recorded.length >= maxReportsPerRun) return;
    if (!_recorded.add(report.signature)) return;
    _isReady ? _queue.add(report) : _held.add(report);
  }

  // Turning it off deletes what wasn't sent, and turning it on starts afresh.
  void _followSwitch() {
    if (_isOn.value == _wasOn) return;
    _wasOn = _isOn.value;
    if (_wasOn) _cutoff.moveToNow();
    _recorded.clear();
    _held.clear();
    _queue.clear();
  }

  void dispose() {
    _isDisposed = true;
    _source.dispose();
    _crashes.dispose();
    _isOn.removeListener(_followSwitch);
  }
}
