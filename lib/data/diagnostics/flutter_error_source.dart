import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/error_source.dart';

/// Hooks Flutter's two error handlers. The handlers set before it still run
/// first, so errors reach the console as they would without it.
class FlutterErrorSource implements ErrorSource {
  FlutterErrorSource(this._builder)
    : _earlierOnError = FlutterError.onError,
      _earlierOnUncaught = PlatformDispatcher.instance.onError {
    FlutterError.onError = _handleReported;
    PlatformDispatcher.instance.onError = _handleUncaught;
  }

  final ErrorReportBuilder _builder;
  final FlutterExceptionHandler? _earlierOnError;
  final ErrorCallback? _earlierOnUncaught;
  void Function(DiagnosticReport report)? _listener;
  bool _isHandingOver = false;

  @override
  set onReport(void Function(DiagnosticReport report) listener) =>
      _listener = listener;

  void _handleReported(FlutterErrorDetails details) {
    _earlierOnError?.call(details);
    if (!details.silent) _handOver(() => _builder.reported(details));
  }

  bool _handleUncaught(Object error, StackTrace stack) {
    final isHandled = _earlierOnUncaught?.call(error, stack) ?? false;
    _handOver(() => _builder.uncaught(error, stack));
    return isHandled;
  }

  // An error raised in here must neither escape into the code that reported
  // the first one nor be reported in turn, which could go on forever.
  void _handOver(DiagnosticReport Function() build) {
    final listener = _listener;
    if (listener == null || _isHandingOver) return;
    _isHandingOver = true;
    try {
      listener(build());
    } on Object {
      return;
    } finally {
      _isHandingOver = false;
    }
  }

  /// Leaves a handler that was set after this one, even if it still calls
  /// this one.
  @override
  void dispose() {
    _listener = null;
    if (FlutterError.onError == _handleReported) {
      FlutterError.onError = _earlierOnError;
    }
    if (PlatformDispatcher.instance.onError == _handleUncaught) {
      PlatformDispatcher.instance.onError = _earlierOnUncaught;
    }
  }
}
