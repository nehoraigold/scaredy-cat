import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';
import 'package:scaredy_cat/data/local_notification_permissions.dart';
import 'package:scaredy_cat/data/notification_plugin_queue.dart';
import 'package:scaredy_cat/data/warning_notification_ids.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/background_warning_scheduler.dart';

/// Movie background warnings as scheduled local notifications, on
/// [WarningNotificationIds.movieIds] only, so the warning test survives.
///
/// Every call goes through the shared [NotificationPluginQueue], so a
/// failure anywhere turns background warnings off for the rest of the
/// session, which the viewer sees as denied.
class LocalNotificationBackgroundWarnings
    implements BackgroundWarningPermission, BackgroundWarningScheduler {
  LocalNotificationBackgroundWarnings({
    required this._queue,
    required this._permissions,
    this._now = DateTime.now,
  });

  /// The plugin rejects a time in the past and sends times in whole
  /// seconds, so a warning due sooner than this is skipped.
  static const minimumLead = Duration(seconds: 1);

  final NotificationPluginQueue _queue;
  final LocalNotificationPermissions _permissions;
  final DateTime Function() _now;

  // The platforms never prompt again after a denial, so a request after the
  // first in this process only reads the result.
  bool _hasAsked = false;

  @override
  Future<BackgroundWarningAccess> check() => _queue.run(
    (_) => _readAccess(),
    onFailure: BackgroundWarningAccess.denied,
  );

  @override
  Future<BackgroundWarningAccess> request() => _queue.run((_) async {
    if (!_hasAsked) {
      _hasAsked = true;
      await _permissions.ask();
    }
    return _readAccess();
  }, onFailure: BackgroundWarningAccess.denied);

  @override
  void scheduleAt(List<DateTime> times) => _runLater((plugin) async {
    await _cancelMovieWarnings(plugin);
    final earliest = _now().add(minimumLead);
    final ids = WarningNotificationIds.movieIds;
    for (final (index, time) in times.take(ids.length).indexed) {
      if (time.isBefore(earliest)) continue;
      await JumpScareNotification.schedule(plugin, id: ids[index], time: time);
    }
  });

  @override
  void cancelAll() => _runLater(_cancelMovieWarnings);

  Future<BackgroundWarningAccess> _readAccess() async {
    if (await _permissions.isGranted()) return BackgroundWarningAccess.allowed;
    return _hasAsked
        ? BackgroundWarningAccess.denied
        : BackgroundWarningAccess.notRequested;
  }

  // Cancelling by id, never cancelAll, leaves the warning test alone; it
  // still clears delivered movie warnings.
  static Future<void> _cancelMovieWarnings(
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    for (final id in WarningNotificationIds.movieIds) {
      await plugin.cancel(id: id);
    }
  }

  void _runLater(
    Future<void> Function(FlutterLocalNotificationsPlugin plugin) action,
  ) => unawaited(_queue.run(action, onFailure: null));
}
