import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';
import 'package:scaredy_cat/data/warnings/local_notification_permissions.dart';
import 'package:scaredy_cat/data/warnings/notification_plugin_queue.dart';
import 'package:scaredy_cat/data/warnings/warning_notification_ids.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';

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
  Future<Set<DateTime>> scheduleAt(List<DateTime> times) =>
      _queue.run((plugin) async {
        await _cancelMovieWarnings(plugin);
        if (!await _permissions.isGranted()) return const {};
        final earliest = _now().add(minimumLead);
        final inTime = times
            .take(WarningNotificationIds.movieIds.length)
            .where((time) => !time.isBefore(earliest))
            .toList(growable: false);
        await _scheduleAllOrNone(plugin, inTime);
        return inTime.toSet();
      }, onFailure: const {});

  @override
  void cancelAll() =>
      unawaited(_queue.run(_cancelMovieWarnings, onFailure: null));

  // The queue makes no more calls after a failure, so the warnings are
  // cancelled even when the pending list can't be read.
  @override
  Future<int?> takeBackAll() => _queue.run((plugin) async {
    try {
      final pending = await plugin.pendingNotificationRequests();
      return pending.where(_isMovieWarning).length;
    } finally {
      await _cancelMovieWarnings(plugin);
    }
  }, onFailure: null);

  static bool _isMovieWarning(PendingNotificationRequest request) =>
      WarningNotificationIds.movieIds.contains(request.id);

  // After a failure the app warns about every scare and the queue makes no
  // more calls, so the warnings already scheduled must be cancelled here.
  static Future<void> _scheduleAllOrNone(
    FlutterLocalNotificationsPlugin plugin,
    List<DateTime> times,
  ) async {
    final ids = WarningNotificationIds.movieIds;
    try {
      for (final (index, time) in times.indexed) {
        await JumpScareNotification.schedule(
          plugin,
          id: ids[index],
          time: time,
        );
      }
    } on Object {
      await _cancelMovieWarnings(plugin);
      rethrow;
    }
  }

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
}
