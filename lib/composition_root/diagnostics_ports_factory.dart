import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/diagnostics/android_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/flutter_error_source.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';
import 'package:scaredy_cat/data/diagnostics/ios_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/no_native_crashes.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_report_builder.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

abstract final class DiagnosticsPortsFactory {
  /// Null when no backend is configured: nobody would get the reports, so
  /// none are made.
  static DiagnosticsPorts? create(
    StartupInputs inputs, {
    required PreferenceStore preferenceStore,
    required BuildInfo buildInfo,
  }) {
    if (BackendUri.isUnset(inputs.backendUrl)) return null;
    final errorReports = ErrorReportBuilder(
      platform: _platformName(inputs),
      build: buildInfo,
    );
    return DiagnosticsPorts(
      createErrorSource: () => FlutterErrorSource(errorReports),
      createCrashSource: _crashSourceFactory(
        inputs,
        preferenceStore: preferenceStore,
        buildInfo: buildInfo,
      ),
      store: PreferenceReportStore(preferenceStore),
      usageStore: PreferenceReportStore(
        preferenceStore,
        key: PreferenceReportStore.usageKey,
      ),
      usageReports: UsageReportBuilder(
        platform: _platformName(inputs),
        build: buildInfo,
      ),
      sender: HttpReportSender(
        client: inputs.createHttpClient(),
        baseUri: BackendUri.parse(inputs.backendUrl),
      ),
    );
  }

  static NativeCrashSource Function() _crashSourceFactory(
    StartupInputs inputs, {
    required PreferenceStore preferenceStore,
    required BuildInfo buildInfo,
  }) {
    final reports = NativeCrashReportBuilder(
      platform: _platformName(inputs),
      build: buildInfo,
    );
    return switch (inputs.platform) {
      TargetPlatform.android when !inputs.isWeb => () => AndroidCrashSource(
        reports,
        preferenceStore,
      ),
      TargetPlatform.iOS when !inputs.isWeb => () => IosCrashSource(reports),
      _ => NoNativeCrashes.new,
    };
  }

  static String _platformName(StartupInputs inputs) =>
      inputs.isWeb ? 'web' : inputs.platform.name.toLowerCase();
}
