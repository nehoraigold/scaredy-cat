import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_report_builder.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';

import 'fake_app_use.dart';
import 'fake_app_visibility.dart';
import 'fake_background_warning_permission.dart';
import 'fake_error_source.dart';
import 'fake_native_crash_source.dart';
import 'fake_one_shot_timer.dart';
import 'fake_playback_clock.dart';
import 'fake_ports.dart';
import 'in_memory_report_store.dart';
import 'recording_background_warning_scheduler.dart';
import 'recording_haptic_device.dart';
import 'recording_jump_scare_alert.dart';
import 'recording_report_sender.dart';
import 'recording_screen_wake_lock.dart';
import 'recording_tap_feedback.dart';
import 'recording_warning_test_sender.dart';

void main() {
  group('#494 AC-7: an override is the exact member of the group', () {
    test('playbackTimers', () {
      FakePlaybackClock createClock() => FakePlaybackClock();
      FakeOneShotTimer createAutoEndTimer() => FakeOneShotTimer();
      final timers = FakePorts.playbackTimers(
        createClock: createClock,
        createAutoEndTimer: createAutoEndTimer,
      );

      expect(timers.createClock, same(createClock));
      expect(timers.createAutoEndTimer, same(createAutoEndTimer));
    });

    test('haptics', () {
      final device = RecordingHapticDevice();
      final jumpScareAlert = RecordingJumpScareAlert();
      final tapFeedback = RecordingTapFeedback();
      final haptics = FakePorts.haptics(
        device: device,
        jumpScareAlert: jumpScareAlert,
        tapFeedback: tapFeedback,
      );

      expect(haptics.device, same(device));
      expect(haptics.jumpScareAlert, same(jumpScareAlert));
      expect(haptics.tapFeedback, same(tapFeedback));
    });

    test('device', () {
      FakeAppVisibility createAppVisibility() => FakeAppVisibility();
      FakeAppUse createAppUse() => FakeAppUse();
      final screenWakeLock = RecordingScreenWakeLock();
      final device = FakePorts.device(
        createAppVisibility: createAppVisibility,
        createAppUse: createAppUse,
        screenWakeLock: screenWakeLock,
      );

      expect(device.createAppVisibility, same(createAppVisibility));
      expect(device.createAppUse, same(createAppUse));
      expect(device.screenWakeLock, same(screenWakeLock));
    });

    test('diagnostics', () {
      FakeErrorSource createErrorSource() => FakeErrorSource();
      FakeNativeCrashSource createCrashSource() => FakeNativeCrashSource();
      final store = InMemoryReportStore();
      final usageStore = InMemoryReportStore();
      const usageReports = UsageReportBuilder(
        platform: 'ios',
        build: BuildInfo.unknown,
      );
      final sender = RecordingReportSender();
      final ports = FakePorts.diagnostics(
        createErrorSource: createErrorSource,
        createCrashSource: createCrashSource,
        store: store,
        usageStore: usageStore,
        usageReports: usageReports,
        sender: sender,
      );

      expect(ports.createErrorSource, same(createErrorSource));
      expect(ports.createCrashSource, same(createCrashSource));
      expect(ports.store, same(store));
      expect(ports.usageStore, same(usageStore));
      expect(ports.usageReports, same(usageReports));
      expect(ports.sender, same(sender));
    });

    test('backgroundWarnings', () {
      final permission = FakeBackgroundWarningPermission();
      final scheduler = RecordingBackgroundWarningScheduler();
      final testSender = RecordingWarningTestSender();
      final ports = FakePorts.backgroundWarnings(
        permission: permission,
        scheduler: scheduler,
        testSender: testSender,
        destination: WarningDestination.phoneOrWatch,
      );

      expect(ports.permission, same(permission));
      expect(ports.scheduler, same(scheduler));
      expect(ports.testSender, same(testSender));
      expect(ports.destination, WarningDestination.phoneOrWatch);
    });
  });

  group('#494 AC-8: with no overrides, nothing stateful is shared', () {
    test('playbackTimers creates a new clock and timer per call', () {
      final timers = FakePorts.playbackTimers();

      expect(timers.createClock(), isNot(same(timers.createClock())));
      expect(
        timers.createAutoEndTimer(),
        isNot(same(timers.createAutoEndTimer())),
      );
    });

    test('haptics', () {
      final first = FakePorts.haptics();
      final second = FakePorts.haptics();

      expect(first.device, isNot(same(second.device)));
      expect(first.jumpScareAlert, isNot(same(second.jumpScareAlert)));
      expect(first.tapFeedback, isNot(same(second.tapFeedback)));
    });

    test('device, whose factories create a new fake per call', () {
      final first = FakePorts.device();
      final second = FakePorts.device();

      expect(first.screenWakeLock, isNot(same(second.screenWakeLock)));
      expect(
        first.createAppVisibility(),
        isNot(same(first.createAppVisibility())),
      );
      expect(first.createAppUse(), isNot(same(first.createAppUse())));
    });

    test('diagnostics, which creates a new source per call', () {
      final first = FakePorts.diagnostics();
      final second = FakePorts.diagnostics();

      expect(first.createErrorSource(), isNot(same(first.createErrorSource())));
      expect(first.createCrashSource(), isNot(same(first.createCrashSource())));
      expect(first.store, isNot(same(second.store)));
      expect(first.usageStore, isNot(same(second.usageStore)));
      expect(first.usageStore, isNot(same(first.store)));
      expect(first.sender, isNot(same(second.sender)));
    });

    test('backgroundWarnings, which arrive nowhere', () {
      final first = FakePorts.backgroundWarnings();
      final second = FakePorts.backgroundWarnings();

      expect(first.permission, isNot(same(second.permission)));
      expect(first.scheduler, isNot(same(second.scheduler)));
      expect(first.testSender, isNot(same(second.testSender)));
      expect(first.destination, WarningDestination.none);
    });
  });
}
