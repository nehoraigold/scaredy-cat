import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/diagnostics/usage_queue.dart';
import 'package:scaredy_cat/application/diagnostics/usage_source.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_event.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_report_builder.dart';

/// Queues what the viewer does while Usage data is on. It alone decides that,
/// so the sources, the queue and the delivery never read the switch. Events
/// from before the saved choice is known are dropped.
class UsageRecorder {
  UsageRecorder({
    required this._sources,
    required this._isOn,
    required this._choiceLoaded,
    required this._reports,
    required this._queue,
  }) {
    _isOn.addListener(_clearWhenOff);
    for (final source in _sources) {
      source.onEvent = _record;
    }
    unawaited(_start());
  }

  final List<UsageSource> _sources;
  final ValueListenable<bool> _isOn;

  /// Until it completes, [_isOn] may not be what the user chose.
  final Future<void> _choiceLoaded;
  final UsageReportBuilder _reports;
  final UsageQueue _queue;
  bool _isReady = false;
  bool _isDisposed = false;

  Future<void> _start() async {
    await _choiceLoaded;
    if (_isDisposed) return;
    // Clearing at every launch while off also finishes a delete that failed
    // in an earlier run.
    _isOn.value ? await _queue.load() : _queue.clear();
    _isReady = true;
  }

  void _record(UsageEvent event) {
    if (_isReady && _isOn.value) _queue.add(_reports.of(event));
  }

  // Turning it on clears nothing: reading a saved "on" looks the same, and
  // clearing then would delete what the last run didn't send.
  void _clearWhenOff() {
    if (!_isOn.value) _queue.clear();
  }

  void dispose() {
    _isDisposed = true;
    for (final source in _sources) {
      source.dispose();
    }
    _isOn.removeListener(_clearWhenOff);
  }
}
