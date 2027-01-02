import 'package:scaredy_cat/composition_root/background_warning_ports.dart';
import 'package:scaredy_cat/composition_root/device_ports.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/composition_root/haptic_ports.dart';
import 'package:scaredy_cat/composition_root/playback_timers.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';
import 'package:scaredy_cat/domain/device/screen_wake_lock.dart';
import 'package:scaredy_cat/domain/diagnostics/error_source.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_report_builder.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/haptics/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/playback/one_shot_timer.dart';
import 'package:scaredy_cat/domain/playback/playback_clock.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

import 'fake_app_use.dart';
import 'fake_app_visibility.dart';
import 'fake_background_warning_permission.dart';
import 'fake_error_source.dart';
import 'fake_native_crash_source.dart';
import 'fake_one_shot_timer.dart';
import 'fake_playback_clock.dart';
import 'in_memory_report_store.dart';
import 'recording_background_warning_scheduler.dart';
import 'recording_haptic_device.dart';
import 'recording_jump_scare_alert.dart';
import 'recording_phone_animation_limit.dart';
import 'recording_report_sender.dart';
import 'recording_screen_wake_lock.dart';
import 'recording_tap_feedback.dart';
import 'recording_warning_test_sender.dart';

/// The app's port groups over new fakes. A test passes only the members it
/// checks.
abstract final class FakePorts {
  static PlaybackTimers playbackTimers({
    PlaybackClock Function() createClock = FakePlaybackClock.new,
    OneShotTimer Function() createAutoEndTimer = FakeOneShotTimer.new,
  }) => PlaybackTimers(
    createClock: createClock,
    createAutoEndTimer: createAutoEndTimer,
  );

  static HapticPorts haptics({
    HapticDevice? device,
    JumpScareAlert? jumpScareAlert,
    TapFeedback? tapFeedback,
  }) => HapticPorts(
    device: device ?? RecordingHapticDevice(),
    jumpScareAlert: jumpScareAlert ?? RecordingJumpScareAlert(),
    tapFeedback: tapFeedback ?? RecordingTapFeedback(),
  );

  static DevicePorts device({
    AppVisibility Function() createAppVisibility = FakeAppVisibility.new,
    AppUse Function() createAppUse = FakeAppUse.new,
    ScreenWakeLock? screenWakeLock,
    PhoneAnimationLimit? animationLimit,
  }) => DevicePorts(
    createAppVisibility: createAppVisibility,
    createAppUse: createAppUse,
    screenWakeLock: screenWakeLock ?? RecordingScreenWakeLock(),
    animationLimit: animationLimit ?? RecordingPhoneAnimationLimit(),
  );

  static DiagnosticsPorts diagnostics({
    ErrorSource Function() createErrorSource = FakeErrorSource.new,
    NativeCrashSource Function() createCrashSource = FakeNativeCrashSource.new,
    ReportStore? store,
    ReportStore? usageStore,
    UsageReportBuilder usageReports = const UsageReportBuilder(
      platform: 'android',
      build: BuildInfo.unknown,
    ),
    ReportSender? sender,
  }) => DiagnosticsPorts(
    createErrorSource: createErrorSource,
    createCrashSource: createCrashSource,
    store: store ?? InMemoryReportStore(),
    usageStore: usageStore ?? InMemoryReportStore(),
    usageReports: usageReports,
    sender: sender ?? RecordingReportSender(),
  );

  static BackgroundWarningPorts backgroundWarnings({
    BackgroundWarningPermission? permission,
    BackgroundWarningScheduler? scheduler,
    WarningTestSender? testSender,
    WarningDestination destination = WarningDestination.none,
  }) => BackgroundWarningPorts(
    permission: permission ?? FakeBackgroundWarningPermission(),
    scheduler: scheduler ?? RecordingBackgroundWarningScheduler(),
    testSender: testSender ?? RecordingWarningTestSender(),
    destination: destination,
  );
}
