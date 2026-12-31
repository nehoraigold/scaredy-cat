import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';
import 'package:scaredy_cat/data/warnings/local_notification_permissions.dart';

import '../fakes/fake_notification_platform.dart';

final _plugin = FlutterLocalNotificationsPlugin();
final _permissions = LocalNotificationPermissions(_plugin);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('iOS', () {
    late FakeNotificationPlatform platform;

    setUp(() => platform = FakeNotificationPlatform.start(TargetPlatform.iOS));

    test('AC-4: the prompt asks for alerts and sound', () async {
      platform.grantAll(granted: false);
      await _permissions.ask();

      final arguments =
          platform.callsTo('requestPermissions').single.arguments
              as Map<Object?, Object?>;
      expect(arguments['alert'], isTrue);
      expect(arguments['sound'], isTrue);
      expect(arguments['badge'], isFalse);
    });

    test('E-1: start-up asks for no permission', () async {
      await _plugin.initialize(settings: JumpScareNotification.initialization);

      final settings =
          platform.callsTo('initialize').single.arguments
              as Map<Object?, Object?>;
      expect(settings['requestAlertPermission'], isFalse);
      expect(settings['requestSoundPermission'], isFalse);
      expect(platform.methods, isNot(contains('requestPermissions')));
    });

    test('E-2: alerts without sound still count as granted', () async {
      platform.results['checkPermissions'] = {
        'isEnabled': true,
        'isAlertEnabled': true,
        'isSoundEnabled': false,
      };

      expect(await _permissions.isGranted(), isTrue);
    });

    test('E-4: a refused prompt is not granted', () async {
      platform.grantAll(granted: false);
      await _permissions.ask();

      expect(await _permissions.isGranted(), isFalse);
    });
  });

  test('E-3: asking on Android makes no iOS request', () async {
    final platform = FakeNotificationPlatform.start(TargetPlatform.android)
      ..grantAll(granted: true);

    await expectLater(_permissions.ask(), completes);
    expect(platform.methods, contains('requestNotificationsPermission'));
    expect(platform.methods, isNot(contains('requestPermissions')));
  });
}
