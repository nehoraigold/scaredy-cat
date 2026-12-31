import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// What the viewer sees and feels from a background warning, and the only
/// place that knows it. It says a scare is coming, never which one, so it
/// can't spoil the movie.
abstract final class JumpScareNotification {
  static const title = 'Jump scare coming up';

  // Android never changes a channel after creating it, so a later change to
  // its sound or vibration needs a new channel id.
  static const channelId = 'jump_scare_warnings';
  static const channelName = 'Jump scare warnings';
  static const channelDescription = 'Quiet buzz at each jump scare';

  static const android = AndroidNotificationDetails(
    channelId,
    channelName,
    channelDescription: channelDescription,
    playSound: false,
    enableLights: false,
    channelShowBadge: false,
    visibility: NotificationVisibility.public,
  );

  /// A bundled file of pure silence in the iOS Runner.
  static const iosSound = 'silence.wav';

  // The silent sound carries the vibration: a soundless iOS notification
  // doesn't vibrate, and the default sound would be heard in a theater.
  // A time-sensitive level would need a new entitlement.
  static const darwin = DarwinNotificationDetails(
    presentAlert: false,
    presentBadge: false,
    presentSound: true,
    sound: iosSound,
    presentBanner: false,
    presentList: false,
    interruptionLevel: InterruptionLevel.active,
  );

  static const details = NotificationDetails(android: android, iOS: darwin);

  /// Schedules one warning, real or test, so both look and buzz the same.
  static Future<void> schedule(
    FlutterLocalNotificationsPlugin plugin, {
    required int id,
    required DateTime time,
  }) => plugin.zonedSchedule(
    id: id,
    scheduledDate: tz.TZDateTime.from(time.toUtc(), tz.UTC),
    notificationDetails: details,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    title: title,
  );

  /// Asks for no permission: the viewer asks from the Ready screen.
  static const initialization = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
    ),
  );
}
