import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/crash_report_recorder.dart';
import 'package:scaredy_cat/application/diagnostics/report_delivery.dart';
import 'package:scaredy_cat/application/diagnostics/report_queue.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/data/diagnostics/diagnostic_report_codec.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_error_source.dart';
import '../fakes/fake_playback_status_source.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_report_sender.dart';
import '../fakes/report_builder.dart';

/// What an earlier run leaves in the preferences: [reports] not sent, and the
/// switch as [isOn], null for never chosen.
InMemoryPreferenceStore savedReports(
  List<DiagnosticReport> reports, {
  bool? isOn,
}) => InMemoryPreferenceStore({
  CrashReportsPreference.key: ?isOn,
  if (reports.isNotEmpty)
    PreferenceReportStore.key: const DiagnosticReportCodec().encode(reports),
});

/// One run of the app's crash reporting over [store], with everything real
/// but the errors, the backend and the phone.
class CrashReportsRig {
  CrashReportsRig(this.store)
    : preference = CrashReportsPreference(store),
      queue = ReportQueue(PreferenceReportStore(store)) {
    _recorder = CrashReportRecorder(
      source: source,
      preference: preference,
      queue: queue,
    );
    _delivery = ReportDelivery(
      queue: queue,
      sender: sender,
      playback: playback,
      visibility: visibility,
    );
    addTearDown(close);
  }

  /// A run whose saved choice and reports are already read.
  static Future<CrashReportsRig> started([PreferenceStore? store]) async {
    final rig = CrashReportsRig(store ?? InMemoryPreferenceStore());
    await pumpEventQueue();
    return rig;
  }

  final PreferenceStore store;
  final CrashReportsPreference preference;
  final ReportQueue queue;
  final source = FakeErrorSource();
  final sender = RecordingReportSender();
  final playback = FakePlaybackStatusSource();
  final visibility = FakeAppVisibility();
  late final CrashReportRecorder _recorder;
  late final ReportDelivery _delivery;
  bool _isClosed = false;

  /// Raises a failure named [name] and waits for what follows.
  Future<void> raise(String name) {
    source.raise(buildReport(name: name));
    return pumpEventQueue();
  }

  /// Flips the switch and waits for the save and what follows.
  Future<void> turn({required bool on}) async {
    await preference.choose(value: on);
    await pumpEventQueue();
  }

  Future<String?> savedQueue() => store.readString(PreferenceReportStore.key);

  /// Ends this run, as closing the app does.
  void close() {
    if (_isClosed) return;
    _isClosed = true;
    _delivery.dispose();
    _recorder.dispose();
  }
}
