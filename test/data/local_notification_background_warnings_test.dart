import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes/fake_notification_platform.dart';
import 'notification_rig.dart';

String _utcSeconds(DateTime time) =>
    time.toUtc().toIso8601String().split('.').first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationRig rig;
  FakeNotificationPlatform platform() => rig.platform;

  setUp(() => rig = NotificationRig.allowed());

  group('AC-17: scheduleAt', () {
    test('replaces pending warnings with one per time, in UTC', () async {
      final first = DateTime.now().add(const Duration(minutes: 5));
      final second = first.add(const Duration(minutes: 1));
      await rig.warnings.scheduleAt([first, second]);

      expect(platform().methods, [
        'initialize',
        ...cancelMovieWarnings,
        ...readAndroidAccess,
        'zonedSchedule',
        'zonedSchedule',
      ]);
      final scheduled = platform().callsTo('zonedSchedule').toList();
      for (final (id, time) in [first, second].indexed) {
        final arguments = scheduled[id].arguments as Map<Object?, Object?>;
        expect(arguments['id'], id);
        expect(arguments['timeZoneName'], tz.UTC.name);
        expect(arguments['scheduledDateTime'], _utcSeconds(time));
      }
    });

    test('uses exact alarms and the generic notification', () async {
      await rig.warnings.scheduleAt([
        DateTime.now().add(const Duration(hours: 1)),
      ]);

      final arguments =
          platform().callsTo('zonedSchedule').single.arguments
              as Map<Object?, Object?>;
      expect(arguments['title'], JumpScareNotification.title);
      expect(arguments['body'], isNull);
      final specifics = arguments['platformSpecifics'] as Map<Object?, Object?>;
      expect(specifics['scheduleMode'], 'exactAllowWhileIdle');
      expect(specifics['channelId'], JumpScareNotification.channelId);
    });

    test('skips a time too close to fire on time', () async {
      await rig.warnings.scheduleAt([DateTime.now()]);

      expect(platform().callsTo('zonedSchedule'), isEmpty);
    });

    test('#419 AC-27: calls take effect in the order they were made', () async {
      final scheduled = rig.warnings.scheduleAt([
        DateTime.now().add(const Duration(hours: 1)),
      ]);
      rig.warnings.cancelAll();
      await rig.warnings.check();

      expect(platform().methods, [
        'initialize',
        ...cancelMovieWarnings,
        ...readAndroidAccess,
        'zonedSchedule',
        ...cancelMovieWarnings,
        ...readAndroidAccess,
      ]);
      expect(platform().pending, isEmpty);
      await expectLater(scheduled, completion(hasLength(1)));
    });

    test('initializes once and asks for no permission', () async {
      rig.warnings
        ..cancelAll()
        ..cancelAll();
      await rig.warnings.check();

      expect(platform().callsTo('initialize'), hasLength(1));
      expect(
        platform().methods,
        isNot(contains('requestNotificationsPermission')),
      );
      expect(
        platform().methods,
        isNot(contains('requestExactAlarmsPermission')),
      );
    });
  });

  group('AC-18: a failure never throws and turns warnings off', () {
    for (final method in [
      'initialize',
      'cancel',
      'zonedSchedule',
      'areNotificationsEnabled',
      'requestNotificationsPermission',
    ]) {
      test('when $method fails', () async {
        final reported = recordReportedErrors();
        platform().failing.add(method);
        final warnings = rig.warnings;
        await warnings.scheduleAt([
          DateTime.now().add(const Duration(hours: 1)),
        ]);
        await warnings.request();

        expect(reported, hasLength(1));
        expect(reported.single.library, 'background warnings');
        expect(await warnings.check(), BackgroundWarningAccess.denied);

        final callsAfterFailure = platform().calls.length;
        await warnings.scheduleAt([
          DateTime.now().add(const Duration(hours: 2)),
        ]);
        expect(platform().calls, hasLength(callsAfterFailure));
      });
    }

    test('when the plugin fails with a non-platform error', () async {
      final reported = recordReportedErrors();
      // A malformed answer makes the plugin throw a TypeError, not a
      // PlatformException.
      platform().results['areNotificationsEnabled'] = 'not a bool';
      final warnings = rig.warnings;

      expect(await warnings.check(), BackgroundWarningAccess.denied);
      expect(reported, hasLength(1));
      expect(reported.single.exception, isNot(isA<PlatformException>()));

      final callsAfterFailure = platform().calls.length;
      await warnings.scheduleAt([DateTime.now().add(const Duration(hours: 1))]);
      warnings.cancelAll();
      expect(await warnings.request(), BackgroundWarningAccess.denied);
      expect(await warnings.check(), BackgroundWarningAccess.denied);
      expect(platform().calls, hasLength(callsAfterFailure));
      expect(reported, hasLength(1));
    });
  });
}
