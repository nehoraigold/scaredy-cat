import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

/// The notification plugin's native side on Android or iOS, faked at its
/// method channel: it records every call and answers as the test sets.
class FakeNotificationPlatform {
  FakeNotificationPlatform._();

  /// Pretends to run on [platform] for the rest of the current test.
  factory FakeNotificationPlatform.start(TargetPlatform platform) {
    final fake = FakeNotificationPlatform._();
    debugDefaultTargetPlatformOverride = platform;
    FlutterLocalNotificationsPlatform.instance =
        platform == TargetPlatform.android
        ? AndroidFlutterLocalNotificationsPlugin()
        : IOSFlutterLocalNotificationsPlugin();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, fake._handle);
    addTearDown(() {
      messenger.setMockMethodCallHandler(_channel, null);
      debugDefaultTargetPlatformOverride = null;
    });
    return fake;
  }

  final calls = <MethodCall>[];

  /// What each method returns, by name. Missing ones return null.
  final results = <String, Object?>{'initialize': true};

  /// Methods that fail with a [PlatformException].
  final failing = <String>{};

  /// Methods that fail once, on this call to them, counting from 1.
  final failingOnCall = <String, int>{};

  List<String> get methods => [for (final call in calls) call.method];

  Iterable<MethodCall> callsTo(String method) =>
      calls.where((call) => call.method == method);

  /// Grants or refuses everything [LocalNotificationPermissions] reads.
  void grantAll({required bool granted}) => results.addAll({
    'areNotificationsEnabled': granted,
    'canScheduleExactNotifications': granted,
    'requestNotificationsPermission': granted,
    'checkPermissions': {'isEnabled': granted},
    'requestPermissions': granted,
  });

  /// Ids scheduled and not yet cancelled or delivered.
  final pending = <int>{};

  /// Ids shown to the viewer and not yet cancelled.
  final delivered = <int>{};

  /// Pretends every pending notification came due and was shown.
  void deliverAll() {
    delivered.addAll(pending);
    pending.clear();
  }

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call);
    if (_fails(call.method)) {
      throw PlatformException(code: 'failed', message: call.method);
    }
    _track(call);
    return call.method == 'pendingNotificationRequests'
        ? [
            for (final id in pending) {'id': id},
          ]
        : results[call.method];
  }

  bool _fails(String method) =>
      failing.contains(method) ||
      failingOnCall[method] == callsTo(method).length;

  void _track(MethodCall call) {
    switch (call.method) {
      case 'zonedSchedule':
        pending.add(_id(call.arguments));
      case 'cancel':
        final id = _id(call.arguments);
        pending.remove(id);
        delivered.remove(id);
      case 'cancelAll':
        pending.clear();
        delivered.clear();
    }
  }

  // iOS sends the bare id, Android a map with the id and a tag.
  static int _id(Object? arguments) => switch (arguments) {
    final int id => id,
    final Map<Object?, Object?> map => map['id']! as int,
    _ => throw ArgumentError.value(arguments, 'arguments'),
  };
}
