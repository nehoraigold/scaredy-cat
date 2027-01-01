import 'package:scaredy_cat/domain/diagnostics/error_source.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';

/// How the app learns about its errors and crashes and passes them on.
final class DiagnosticsPorts {
  const DiagnosticsPorts({
    required this.createErrorSource,
    required this.createCrashSource,
    required this.store,
    required this.sender,
  });

  /// A factory rather than an instance: its user disposes it, so a remounted
  /// app must hand out a fresh one.
  final ErrorSource Function() createErrorSource;

  /// A factory, like [createErrorSource].
  final NativeCrashSource Function() createCrashSource;
  final ReportStore store;
  final ReportSender sender;
}
