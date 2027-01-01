import 'package:scaredy_cat/domain/diagnostics/error_source.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';

/// How the app learns about its errors and passes them on.
final class DiagnosticsPorts {
  const DiagnosticsPorts({
    required this.createErrorSource,
    required this.store,
    required this.sender,
  });

  /// A factory rather than an instance: its user disposes it, so a remounted
  /// app must hand out a fresh one.
  final ErrorSource Function() createErrorSource;
  final ReportStore store;
  final ReportSender sender;
}
