import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/local_notification_permissions.dart';
import 'package:scaredy_cat/data/warnings/local_notification_warning_test.dart';
import 'package:scaredy_cat/data/warnings/notification_plugin_queue.dart';
import 'package:scaredy_cat/data/warnings/warning_notification_ids.dart';

import '../fakes/fake_notification_platform.dart';

/// Movie warnings and the warning test over one plugin queue, as the app
/// builds them, on a faked native side.
class NotificationRig {
  NotificationRig._(
    this.platform,
    FlutterLocalNotificationsPlugin plugin,
    DateTime Function() now,
  ) : _queue = NotificationPluginQueue(plugin) {
    warnings = LocalNotificationBackgroundWarnings(
      queue: _queue,
      permissions: LocalNotificationPermissions(plugin),
      now: now,
    );
    test = LocalNotificationWarningTest(_queue);
  }

  factory NotificationRig.start([
    TargetPlatform targetPlatform = TargetPlatform.android,
    DateTime Function() now = DateTime.now,
  ]) => NotificationRig._(
    FakeNotificationPlatform.start(targetPlatform),
    FlutterLocalNotificationsPlugin(),
    now,
  );

  /// [NotificationRig.start] on a phone that already allows notifications.
  factory NotificationRig.allowed([
    TargetPlatform targetPlatform = TargetPlatform.android,
    DateTime Function() now = DateTime.now,
  ]) =>
      NotificationRig.start(targetPlatform, now)
        ..platform.grantAll(granted: true);

  final FakeNotificationPlatform platform;
  final NotificationPluginQueue _queue;
  late final LocalNotificationBackgroundWarnings warnings;
  late final LocalNotificationWarningTest test;
}

/// The plugin calls that clear every movie warning slot, in order.
final List<String> cancelMovieWarnings = [
  for (final _ in WarningNotificationIds.movieIds) 'cancel',
];

/// The plugin calls that read whether warnings can arrive on Android.
const readAndroidAccess = [
  'areNotificationsEnabled',
  'canScheduleExactNotifications',
];

/// Collects every reported failure until the test ends.
List<FlutterErrorDetails> recordReportedErrors() {
  final reported = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = reported.add;
  addTearDown(() => FlutterError.onError = originalOnError);
  return reported;
}
