import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_event.dart';

/// The only place that decides what a report says about a [UsageEvent].
final class UsageReportBuilder {
  const UsageReportBuilder({required this.platform, required this.build});

  final String platform;
  final BuildInfo build;

  /// A new report each time, because the queue removes sent ones by identity.
  DiagnosticReport of(UsageEvent event) => DiagnosticReport(
    kind: event.kind,
    name: event.name,
    platform: platform,
    build: build,
  );
}
