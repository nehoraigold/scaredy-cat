import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

/// Sends reports to the people who fix the app.
abstract interface class ReportSender {
  /// True when the backend accepted or refused [reports] for good, so they
  /// must not be sent again. False when trying later may work. Never throws
  /// for a network failure.
  Future<bool> send(List<DiagnosticReport> reports);
}
