import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

/// The errors raised while the app runs, as reports.
abstract interface class ErrorSource {
  /// Called with each error raised or reported, until [dispose].
  set onReport(void Function(DiagnosticReport report) listener);

  void dispose();
}
