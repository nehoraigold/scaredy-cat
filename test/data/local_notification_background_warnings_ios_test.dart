import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';

import 'notification_rig.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('E-4: every scheduled iOS warning plays the silent sound', () async {
    final rig = NotificationRig.start(TargetPlatform.iOS);
    final start = DateTime.now().add(const Duration(minutes: 5));
    rig.warnings.scheduleAt([
      for (var i = 0; i < 3; i++) start.add(Duration(minutes: i)),
    ]);
    await pumpEventQueue();

    final scheduled = rig.platform.callsTo('zonedSchedule').toList();
    expect(scheduled, hasLength(3));
    for (final call in scheduled) {
      final arguments = call.arguments as Map<Object?, Object?>;
      final specifics = arguments['platformSpecifics'] as Map<Object?, Object?>;
      expect(specifics['presentSound'], isTrue);
      expect(specifics['sound'], JumpScareNotification.iosSound);
    }
  });
}
