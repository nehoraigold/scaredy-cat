import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/data/diagnostics/report_text.dart';
import 'package:scaredy_cat/data/diagnostics/reported_stack.dart';
import 'package:scaredy_cat/data/platform_errors/platform_failure_details.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

/// Picks what a report says about an error. An error's message, code, details
/// and context can quote a movie or a person, so it never reads them.
final class ErrorReportBuilder {
  const ErrorReportBuilder({required this.platform, required this.build});

  final String platform;
  final BuildInfo build;

  /// An error that reached Flutter, or that the app reported itself.
  DiagnosticReport reported(FlutterErrorDetails details) {
    final failure = details is PlatformFailureDetails ? details : null;
    return _report(
      details.exception,
      details.stack,
      kind: failure != null && failure.isWarningFailure
          ? DiagnosticKind.warningFailure
          : DiagnosticKind.error,
      library: details.library,
      action: failure?.action,
    );
  }

  /// An error that nothing caught.
  DiagnosticReport uncaught(Object error, StackTrace stack) =>
      _report(error, stack);

  DiagnosticReport _report(
    Object error,
    StackTrace? stack, {
    DiagnosticKind kind = DiagnosticKind.error,
    String? library,
    String? action,
  }) => DiagnosticReport(
    kind: kind,
    name: ReportText.limit('${error.runtimeType}'),
    platform: platform,
    build: build,
    library: library == null ? null : ReportText.limit(library),
    action: action == null ? null : ReportText.limit(action),
    frames: ReportedStack.framesOf(stack),
  );
}
