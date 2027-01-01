import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/flutter_error_source.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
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
    final builder = ErrorReportBuilder(
      platform: _platformName(inputs.platform, isWeb: inputs.isWeb),
      build: buildInfo,
    );
    return DiagnosticsPorts(
      createErrorSource: () => FlutterErrorSource(builder),
      store: PreferenceReportStore(preferenceStore),
      sender: HttpReportSender(
        client: inputs.createHttpClient(),
        baseUri: BackendUri.parse(inputs.backendUrl),
      ),
    );
  }

  static String _platformName(TargetPlatform platform, {required bool isWeb}) =>
      isWeb ? 'web' : platform.name.toLowerCase();
}
