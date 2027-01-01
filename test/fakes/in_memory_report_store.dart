import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';

/// Keeps the reports in memory, starting with those an earlier run [saved],
/// and counts the writes.
class InMemoryReportStore implements ReportStore {
  InMemoryReportStore([this.saved = const []]);

  List<DiagnosticReport> saved;
  int writeCount = 0;

  @override
  Future<List<DiagnosticReport>> read() async => saved;

  @override
  Future<void> write(List<DiagnosticReport> reports) async {
    writeCount++;
    saved = reports;
  }
}
