import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/error_source.dart';

/// An [ErrorSource] whose errors the test raises.
class FakeErrorSource implements ErrorSource {
  void Function(DiagnosticReport report)? _listener;
  bool isDisposed = false;

  @override
  set onReport(void Function(DiagnosticReport report) listener) =>
      _listener = listener;

  void raise(DiagnosticReport report) => _listener?.call(report);

  void raiseAll(Iterable<DiagnosticReport> reports) => reports.forEach(raise);

  @override
  void dispose() {
    isDisposed = true;
    _listener = null;
  }
}
