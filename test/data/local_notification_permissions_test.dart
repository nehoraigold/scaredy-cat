import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/local_notification_permissions.dart';
import 'package:scaredy_cat/data/warnings/notification_plugin_queue.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';

import '../fakes/fake_notification_platform.dart';

LocalNotificationBackgroundWarnings _warnings() {
  final plugin = FlutterLocalNotificationsPlugin();
  return LocalNotificationBackgroundWarnings(
    queue: NotificationPluginQueue(plugin),
    permissions: LocalNotificationPermissions(plugin),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AC-19: Android', () {
    late FakeNotificationPlatform platform;

    setUp(
      () => platform = FakeNotificationPlatform.start(TargetPlatform.android),
    );

    test('not asked yet reads as notRequested', () async {
      platform.grantAll(granted: false);

      expect(await _warnings().check(), BackgroundWarningAccess.notRequested);
    });

    test('notifications and exact alarms allowed read as allowed', () async {
      platform.grantAll(granted: true);

      expect(await _warnings().check(), BackgroundWarningAccess.allowed);
    });

    test('notifications without exact alarms are not allowed', () async {
      platform
        ..grantAll(granted: true)
        ..results['canScheduleExactNotifications'] = false;

      expect(await _warnings().check(), BackgroundWarningAccess.notRequested);
      expect(await _warnings().request(), BackgroundWarningAccess.denied);
    });

    test('a request opens the exact alarm settings when needed', () async {
      platform
        ..grantAll(granted: true)
        ..results['canScheduleExactNotifications'] = false;
      await _warnings().request();

      expect(platform.methods, contains('requestExactAlarmsPermission'));
    });

    test('no exact alarm settings once notifications are refused', () async {
      platform.grantAll(granted: false);

      expect(await _warnings().request(), BackgroundWarningAccess.denied);
      expect(platform.methods, isNot(contains('requestExactAlarmsPermission')));
    });

    test('a second request after a denial does not prompt again', () async {
      platform.grantAll(granted: false);
      final warnings = _warnings();
      await warnings.request();
      await warnings.request();

      expect(platform.callsTo('requestNotificationsPermission'), hasLength(1));
      expect(await warnings.check(), BackgroundWarningAccess.denied);
    });

    test('a permission granted in settings later reads as allowed', () async {
      platform.grantAll(granted: false);
      final warnings = _warnings();
      await warnings.request();
      platform.grantAll(granted: true);

      expect(await warnings.request(), BackgroundWarningAccess.allowed);
    });
  });

  group('AC-19: iOS', () {
    late FakeNotificationPlatform platform;

    setUp(() => platform = FakeNotificationPlatform.start(TargetPlatform.iOS));

    test('not asked yet reads as notRequested', () async {
      platform.grantAll(granted: false);

      expect(await _warnings().check(), BackgroundWarningAccess.notRequested);
    });

    test('allowed after the prompt, which asks for alerts and sound', () async {
      platform.grantAll(granted: false);
      final warnings = _warnings();
      platform.results['checkPermissions'] = {'isEnabled': true};

      expect(await warnings.request(), BackgroundWarningAccess.allowed);
      final arguments =
          platform.callsTo('requestPermissions').single.arguments
              as Map<Object?, Object?>;
      expect(arguments['alert'], isTrue);
      expect(arguments['sound'], isTrue);
      expect(arguments['badge'], isFalse);
    });

    test('refused reads as denied, and is not asked again', () async {
      platform.grantAll(granted: false);
      final warnings = _warnings();

      expect(await warnings.request(), BackgroundWarningAccess.denied);
      expect(await warnings.request(), BackgroundWarningAccess.denied);
      expect(platform.callsTo('requestPermissions'), hasLength(1));
    });

    test('initializing asks for no permission', () async {
      platform.grantAll(granted: false);
      await _warnings().check();

      final settings =
          platform.callsTo('initialize').single.arguments
              as Map<Object?, Object?>;
      expect(settings['requestAlertPermission'], isFalse);
      expect(settings['requestSoundPermission'], isFalse);
      expect(settings['requestBadgePermission'], isFalse);
    });
  });

  test('a platform the plugin does not run on is never granted', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final permissions = LocalNotificationPermissions(
      FlutterLocalNotificationsPlugin(),
    );

    expect(await permissions.isGranted(), isFalse);
    await expectLater(permissions.ask(), completes);
  });
}
