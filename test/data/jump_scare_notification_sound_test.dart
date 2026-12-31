import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';

void main() {
  const darwin = JumpScareNotification.darwin;
  const android = JumpScareNotification.android;

  test('AC-1a: the iOS warning plays the bundled silent sound', () {
    expect(JumpScareNotification.iosSound, 'silence.wav');
    expect(darwin.sound, JumpScareNotification.iosSound);
    expect(darwin.presentSound, isTrue);
  });

  test('AC-1d: nothing else about the iOS warning changed', () {
    expect(darwin.presentAlert, isFalse);
    expect(darwin.presentBanner, isFalse);
    expect(darwin.presentList, isFalse);
    expect(darwin.presentBadge, isFalse);
    expect(darwin.badgeNumber, isNull);
    expect(darwin.attachments, isNull);
    expect(darwin.threadIdentifier, isNull);
    expect(darwin.categoryIdentifier, isNull);
    expect(darwin.interruptionLevel, InterruptionLevel.active);
  });

  test('AC-3: the Android channel stays silent with vibration', () {
    expect(android.playSound, isFalse);
    expect(android.sound, isNull);
    expect(android.enableVibration, isTrue);
    expect(android.vibrationPattern, isNull);
    expect(android.channelId, 'jump_scare_warnings');
    expect(android.importance, Importance.defaultImportance);
    expect(android.priority, Priority.defaultPriority);
  });

  test('AC-3: only iOS plays a sound, and it is the silent one', () {
    const details = JumpScareNotification.details;

    expect(details.iOS?.sound, JumpScareNotification.iosSound);
    expect(details.android?.playSound, isFalse);
  });
}
