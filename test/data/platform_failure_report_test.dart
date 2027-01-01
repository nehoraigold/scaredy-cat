import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/wakelock_plus_screen_wake_lock.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/haptics/haptic_tap_feedback.dart';
import 'package:scaredy_cat/data/haptics/platform_haptic_device.dart';
import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/data/warnings/notification_plugin_queue.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import '../fakes/fake_notification_platform.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_capture.dart';

const _builder = ErrorReportBuilder(
  platform: 'android',
  build: BuildInfo.unknown,
);

void _failHaptics() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (_) async => throw PlatformException(code: 'failed'),
  );
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// The one report the failure [cause] brings about would become.
  Future<DiagnosticReport> reportOf(void Function() cause) async {
    final captured = captureReports();
    cause();
    await pumpEventQueue();
    return _builder.reported(captured.single);
  }

  void expectReport(
    DiagnosticReport report,
    DiagnosticKind kind,
    String library,
    String action,
  ) {
    expect(report.kind, kind);
    expect(report.library, library);
    expect(report.action, action);
  }

  test('#543 AC-3: a failed tap haptic is an error', () async {
    _failHaptics();

    final report = await reportOf(const HapticTapFeedback().confirmTap);

    expectReport(report, DiagnosticKind.error, 'haptics', 'confirming a tap');
  });

  test('#543 AC-3: an unreadable saved session is an error', () async {
    final store = InMemoryPreferenceStore({
      PreferenceSavedSessionStore.key: 'not JSON',
    });

    final report = await reportOf(
      () => PreferenceSavedSessionStore(store).read().ignore(),
    );

    expectReport(
      report,
      DiagnosticKind.error,
      'session storage',
      'reading the saved session',
    );
  });

  test('#543 AC-3: a failed wake lock is an error', () async {
    final report = await reportOf(
      const WakelockPlusScreenWakeLock().keepScreenOn,
    );

    expect(report.kind, DiagnosticKind.error);
    expect(report.library, isNotEmpty);
    expect(report.action, isNotEmpty);
  });

  test('#543 AC-3: any other failure the app reports is an error', () async {
    final report = await reportOf(
      () => reportPlatformFailure(
        const FormatException('broken'),
        StackTrace.current,
        library: 'movie storage',
        action: 'reading the saved movie list',
      ),
    );

    expectReport(
      report,
      DiagnosticKind.error,
      'movie storage',
      'reading the saved movie list',
    );
  });

  test('#543 AC-8: a failed vibration is a warning failure', () async {
    _failHaptics();

    final report = await reportOf(
      const PlatformHapticDevice(
        platform: TargetPlatform.android,
        isWeb: false,
      ).vibrate,
    );

    expectReport(report, DiagnosticKind.warningFailure, 'haptics', 'vibrating');
  });

  test('#543 AC-9: a failed notification call is a warning failure', () async {
    FakeNotificationPlatform.start(TargetPlatform.android).failing
        .add('initialize');
    final queue = NotificationPluginQueue(FlutterLocalNotificationsPlugin());

    final report = await reportOf(
      () => queue.run((_) async {}, onFailure: null).ignore(),
    );

    expectReport(
      report,
      DiagnosticKind.warningFailure,
      'background warnings',
      'using notifications',
    );
  });
}
