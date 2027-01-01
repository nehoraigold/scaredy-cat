import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/diagnostics/crash_report_recorder.dart';
import 'package:scaredy_cat/application/diagnostics/report_delivery.dart';
import 'package:scaredy_cat/application/diagnostics/report_queue.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';

/// Records the app's errors and sends them. They go below the
/// [PlaybackController] and [CrashReportsPreference] providers they read.
abstract final class DiagnosticsProviders {
  static List<SingleChildWidget> build({
    required DiagnosticsPorts ports,
    required AppVisibility Function() createAppVisibility,
  }) => [
    Provider(create: (_) => ReportQueue(ports.store)),
    // Read by nothing, like the delivery: they live for their side effects
    // and their lifetime.
    Provider(
      lazy: false,
      create: (context) => CrashReportRecorder(
        source: ports.createErrorSource(),
        preference: context.read<CrashReportsPreference>(),
        queue: context.read<ReportQueue>(),
      ),
      dispose: (_, CrashReportRecorder recorder) => recorder.dispose(),
    ),
    Provider(
      lazy: false,
      create: (context) => ReportDelivery(
        queue: context.read<ReportQueue>(),
        sender: ports.sender,
        playback: context.read<PlaybackController>(),
        visibility: createAppVisibility(),
      ),
      dispose: (_, ReportDelivery delivery) => delivery.dispose(),
    ),
  ];
}
