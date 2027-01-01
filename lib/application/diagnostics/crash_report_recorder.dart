import 'dart:async';

import 'package:scaredy_cat/application/diagnostics/report_queue.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/error_source.dart';

/// Queues the errors of an [ErrorSource] while Crash reports is on. It alone
/// decides that, so the queue and the delivery never read the switch. Until
/// the saved choice is known, it holds the errors in memory.
class CrashReportRecorder {
  CrashReportRecorder({
    required this._source,
    required this._preference,
    required this._queue,
  }) : _wasOn = _preference.isOn {
    _preference.addListener(_followSwitch);
    _source.onReport = _record;
    unawaited(_start());
  }

  /// Bounds an error on every frame, and any loop of failing reports.
  static const maxReportsPerRun = 20;

  final ErrorSource _source;
  final CrashReportsPreference _preference;
  final ReportQueue _queue;
  final _recorded = <String>{};
  final _held = <DiagnosticReport>[];
  bool _wasOn;
  bool _isReady = false;
  bool _isDisposed = false;

  Future<void> _start() async {
    await _preference.load();
    if (_isDisposed) return;
    // Clearing at every launch while off also finishes a delete that failed
    // in an earlier run.
    _preference.isOn ? await _queue.load() : _queue.clear();
    if (_isDisposed) return;
    _isReady = true;
    _held.forEach(_queue.add);
    _held.clear();
  }

  void _record(DiagnosticReport report) {
    if (!_preference.isOn || _recorded.length >= maxReportsPerRun) return;
    if (!_recorded.add(report.signature)) return;
    _isReady ? _queue.add(report) : _held.add(report);
  }

  // Turning it off deletes what wasn't sent, and turning it on starts afresh.
  void _followSwitch() {
    if (_preference.isOn == _wasOn) return;
    _wasOn = _preference.isOn;
    _recorded.clear();
    _held.clear();
    _queue.clear();
  }

  void dispose() {
    _isDisposed = true;
    _source.dispose();
    _preference.removeListener(_followSwitch);
  }
}
