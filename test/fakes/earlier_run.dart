import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/data/diagnostics/diagnostic_report_codec.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import 'report_builder.dart';

/// What an earlier run leaves in the preferences: [reports] not sent, and the
/// Crash reports switch as [isOn], null for never chosen.
Map<String, Object> leftByEarlierRun(
  List<DiagnosticReport> reports, {
  bool? isOn,
}) => {
  CrashReportsPreference.key: ?isOn,
  if (reports.isNotEmpty)
    PreferenceReportStore.key: const DiagnosticReportCodec().encode(reports),
};

/// What an earlier run leaves of the usage data: an event not sent for each
/// of [settings], and the Usage data switch as [isOn], null for never chosen.
Map<String, Object> usageLeftByEarlierRun(
  List<String> settings, {
  bool? isOn = true,
}) => {
  UsageDataPreference.key: ?isOn,
  if (settings.isNotEmpty)
    PreferenceReportStore.usageKey: const DiagnosticReportCodec().encode([
      for (final name in settings)
        buildReport(kind: DiagnosticKind.setting, name: name),
    ]),
};
