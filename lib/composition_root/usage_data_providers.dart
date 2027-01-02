import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/diagnostics/report_delivery.dart';
import 'package:scaredy_cat/application/diagnostics/settings_usage.dart';
import 'package:scaredy_cat/application/diagnostics/timer_usage.dart';
import 'package:scaredy_cat/application/diagnostics/usage_queue.dart';
import 'package:scaredy_cat/application/diagnostics/usage_recorder.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';

/// Records what the viewer does and sends it, apart from crash reports. They
/// go below the [PlaybackController] and every setting they read.
abstract final class UsageDataProviders {
  static List<SingleChildWidget> build({
    required DiagnosticsPorts ports,
    required AppVisibility Function() createAppVisibility,
  }) => [
    Provider(create: (_) => UsageQueue(ports.usageStore)),
    // Read by nothing, like the delivery: they live for their side effects
    // and their lifetime.
    Provider(
      lazy: false,
      create: (context) => UsageRecorder(
        sources: [
          TimerUsage(context.read<PlaybackController>()),
          _settingsUsage(context),
        ],
        isOn: context.read<UsageDataPreference>(),
        choiceLoaded: context.read<UsageDataPreference>().load(),
        reports: ports.usageReports,
        queue: context.read<UsageQueue>(),
      ),
      dispose: (_, UsageRecorder recorder) => recorder.dispose(),
    ),
    Provider(
      lazy: false,
      create: (context) => ReportDelivery(
        queue: context.read<UsageQueue>(),
        sender: ports.sender,
        playback: context.read<PlaybackController>(),
        visibility: createAppVisibility(),
      ),
      dispose: (_, ReportDelivery delivery) => delivery.dispose(),
    ),
  ];

  // Without Usage data: turning it off must not send an event about that.
  static SettingsUsage _settingsUsage(BuildContext context) => SettingsUsage([
    context.read<SpoilerFreePreference>(),
    context.read<CrashReportsPreference>(),
    context.read<WarningLeadTimePreference>(),
    context.read<ScareFilterPreference>(),
    context.read<ReduceMotionPreference>(),
    context.read<KeepScreenOnPreference>(),
  ]);
}
