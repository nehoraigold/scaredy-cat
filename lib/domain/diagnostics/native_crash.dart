import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

/// A crash that closed an earlier run of the app.
final class NativeCrash {
  const NativeCrash({required this.report, required this.notBefore});

  final DiagnosticReport report;

  /// It happened then or later. Decides whether it may be sent, and is never
  /// sent.
  final DateTime notBefore;
}
