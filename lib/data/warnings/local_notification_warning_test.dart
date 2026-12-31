import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';
import 'package:scaredy_cat/data/warnings/notification_plugin_queue.dart';
import 'package:scaredy_cat/data/warnings/warning_notification_ids.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// The warning test as a local notification on its own
/// [WarningNotificationIds.testId], scheduled exactly as a movie warning is,
/// so it is spoiler-free and buzzes the same.
class LocalNotificationWarningTest implements WarningTestSender {
  LocalNotificationWarningTest(this._queue);

  final NotificationPluginQueue _queue;

  @override
  Future<void> sendAt(DateTime time) async {
    final isSent = await _queue.run((plugin) async {
      await plugin.cancel(id: WarningNotificationIds.testId);
      await JumpScareNotification.schedule(
        plugin,
        id: WarningNotificationIds.testId,
        time: time,
      );
      return true;
    }, onFailure: false);
    if (!isSent) throw const WarningTestNotSent();
  }

  @override
  Future<void> cancel() => _queue.run(
    (plugin) => plugin.cancel(id: WarningNotificationIds.testId),
    onFailure: null,
  );
}
