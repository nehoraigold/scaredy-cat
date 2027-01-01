import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

/// The reports not sent yet, kept on the device. It never throws for a
/// storage failure and never reports one, because a report must not cause
/// another: a failed read is empty and a failed write is lost.
abstract interface class ReportStore {
  Future<List<DiagnosticReport>> read();

  /// Replaces what is saved. An empty list leaves nothing on the device.
  Future<void> write(List<DiagnosticReport> reports);
}
