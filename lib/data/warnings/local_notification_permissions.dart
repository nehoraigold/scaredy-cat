import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Reads and asks for what a background warning needs on each platform. A
/// platform the plugin doesn't run on is never granted.
///
/// Android also needs exact alarms, because an inexact one can arrive minutes
/// late, and a late buzz is a false cue.
class LocalNotificationPermissions {
  const LocalNotificationPermissions(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<bool> isGranted() async {
    final android = _android;
    if (android != null) {
      final canNotify = await android.areNotificationsEnabled() ?? false;
      return canNotify && await _canScheduleExactly(android);
    }
    final options = await _ios?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  /// Shows the platform prompts. On Android, once notifications are allowed,
  /// this opens the system page for exact alarms if they are off.
  Future<void> ask() async {
    final android = _android;
    if (android != null) return _askAndroid(android);
    await _ios?.requestPermissions(alert: true, sound: true);
  }

  Future<void> _askAndroid(
    AndroidFlutterLocalNotificationsPlugin android,
  ) async {
    final canNotify = await android.requestNotificationsPermission() ?? false;
    if (!canNotify || await _canScheduleExactly(android)) return;
    await android.requestExactAlarmsPermission();
  }

  static Future<bool> _canScheduleExactly(
    AndroidFlutterLocalNotificationsPlugin android,
  ) async => await android.canScheduleExactNotifications() ?? false;
}
