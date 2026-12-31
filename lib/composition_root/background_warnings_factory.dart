import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:scaredy_cat/data/warnings/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/local_notification_permissions.dart';
import 'package:scaredy_cat/data/warnings/local_notification_warning_test.dart';
import 'package:scaredy_cat/data/warnings/no_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/notification_plugin_queue.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_routing.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// Picks how this platform warns while the app is not in use: notifications
/// on Android and iOS phones, nothing on the web or desktop. Every port shares
/// one plugin queue, and where warnings arrive is decided here, once.
abstract final class BackgroundWarningsFactory {
  static ({
    BackgroundWarningPermission permission,
    BackgroundWarningScheduler scheduler,
    WarningTestSender testSender,
    WarningDestination destination,
  })
  create({required TargetPlatform platform, required bool isWeb}) {
    final isPhone =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS;
    final hasNotifications = !isWeb && isPhone;
    final destination = WarningRouting.destination(
      hasNotifications: hasNotifications,
      canPairWatch: !isWeb && platform == TargetPlatform.iOS,
    );
    if (!hasNotifications) {
      const none = NoBackgroundWarnings();
      return (
        permission: none,
        scheduler: none,
        testSender: none,
        destination: destination,
      );
    }
    final plugin = FlutterLocalNotificationsPlugin();
    final queue = NotificationPluginQueue(plugin);
    final warnings = LocalNotificationBackgroundWarnings(
      queue: queue,
      permissions: LocalNotificationPermissions(plugin),
    );
    return (
      permission: warnings,
      scheduler: warnings,
      testSender: LocalNotificationWarningTest(queue),
      destination: destination,
    );
  }
}
