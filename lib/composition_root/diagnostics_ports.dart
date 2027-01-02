import 'package:scaredy_cat/domain/diagnostics/error_source.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_report_builder.dart';

/// How the app learns about its errors and crashes, and what it needs to pass
/// those and the usage events on.
final class DiagnosticsPorts {
  const DiagnosticsPorts({
    required this.createErrorSource,
    required this.createCrashSource,
    required this.store,
    required this.usageStore,
    required this.usageReports,
    required this.sender,
  });

  /// A factory rather than an instance: its user disposes it, so a remounted
  /// app must hand out a fresh one.
  final ErrorSource Function() createErrorSource;

  /// A factory, like [createErrorSource].
  final NativeCrashSource Function() createCrashSource;

  /// Keeps the errors and crashes, never the usage events.
  final ReportStore store;

  /// Keeps only the usage events.
  final ReportStore usageStore;
  final UsageReportBuilder usageReports;
  final ReportSender sender;
}
