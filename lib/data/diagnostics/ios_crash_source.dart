import 'dart:async';

import 'package:flutter/services.dart';
import 'package:scaredy_cat/data/diagnostics/crash_channel.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';

/// The crashes iOS reports through MetricKit, each once and when it's ready.
class IosCrashSource implements NativeCrashSource {
  IosCrashSource(this._builder);

  final NativeCrashReportBuilder _builder;
  void Function(NativeCrash crash)? _listener;

  // The handler comes first, because iOS can hand over a waiting crash before
  // it answers start.
  @override
  set onCrash(void Function(NativeCrash crash) listener) {
    _listener = listener;
    CrashChannel.channel.setMethodCallHandler(_handOver);
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      await CrashChannel.channel.invokeMethod<void>(CrashChannel.start);
    } on Exception {
      // Crashes then wait for a later launch, and nothing may be reported.
      return;
    }
  }

  Future<void> _handOver(MethodCall call) async {
    if (call.method != CrashChannel.crash) return;
    final crash = _builder.fromIos(call.arguments);
    if (crash != null) _listener?.call(crash);
  }

  @override
  void dispose() {
    if (_listener == null) return;
    _listener = null;
    CrashChannel.channel.setMethodCallHandler(null);
  }
}
