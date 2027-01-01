import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';

/// The one way to call the notification plugin. Calls run one at a time, in
/// the order they were made, after the plugin initializes once. The first
/// failure is reported and turns background warnings off for the rest of
/// the session.
class NotificationPluginQueue {
  NotificationPluginQueue(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void> _queue = Future.value();
  bool _isInitialized = false;
  bool _hasFailed = false;

  /// Runs [action] after every earlier call. Returns [onFailure], without
  /// running it, once any call has failed.
  Future<T> run<T>(
    Future<T> Function(FlutterLocalNotificationsPlugin plugin) action, {
    required T onFailure,
  }) {
    final result = _queue.then((_) => _guarded(action, onFailure));
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<T> _guarded<T>(
    Future<T> Function(FlutterLocalNotificationsPlugin plugin) action,
    T onFailure,
  ) async {
    if (_hasFailed) return onFailure;
    // The ports promise never to throw, so any failure, not only a platform
    // one, is reported and turns background warnings off.
    try {
      await _initialize();
      return await action(_plugin);
    } on Object catch (error, stack) {
      return _fail(error, stack, onFailure);
    }
  }

  Future<void> _initialize() async {
    if (_isInitialized) return;
    await _plugin.initialize(settings: JumpScareNotification.initialization);
    _isInitialized = true;
  }

  T _fail<T>(Object error, StackTrace stack, T onFailure) {
    _hasFailed = true;
    reportPlatformFailure(
      error,
      stack,
      library: 'background warnings',
      action: 'using notifications',
      isWarningFailure: true,
    );
    return onFailure;
  }
}
