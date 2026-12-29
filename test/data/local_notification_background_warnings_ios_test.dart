import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';
import 'package:scaredy_cat/data/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/local_notification_permissions.dart';

import '../fakes/fake_notification_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('E-4: every scheduled iOS warning plays the silent sound', () async {
    final platform = FakeNotificationPlatform.start(TargetPlatform.iOS);
    final plugin = FlutterLocalNotificationsPlugin();
    final start = DateTime.now().add(const Duration(minutes: 5));
    LocalNotificationBackgroundWarnings(
      plugin: plugin,
      permissions: LocalNotificationPermissions(plugin),
    ).scheduleAt([for (var i = 0; i < 3; i++) start.add(Duration(minutes: i))]);
    await pumpEventQueue();

    final scheduled = platform.callsTo('zonedSchedule').toList();
    expect(scheduled, hasLength(3));
    for (final call in scheduled) {
      final arguments = call.arguments as Map<Object?, Object?>;
      final specifics = arguments['platformSpecifics'] as Map<Object?, Object?>;
      expect(specifics['presentSound'], isTrue);
      expect(specifics['sound'], JumpScareNotification.iosSound);
    }
  });
}
