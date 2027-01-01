import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/crash_channel.dart';

/// The native side of [CrashChannel], faked. It answers a start with
/// [answer], or while [heldAnswer] is set only once that completes. A set
/// [failure] is thrown instead.
class FakeCrashChannel {
  FakeCrashChannel._();

  /// Replaces the native side for the rest of the current test.
  factory FakeCrashChannel.start() {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fake = FakeCrashChannel._();
    _messenger.setMockMethodCallHandler(CrashChannel.channel, fake._handle);
    addTearDown(
      () => _messenger.setMockMethodCallHandler(CrashChannel.channel, null),
    );
    return fake;
  }

  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  /// The methods the app called, oldest first.
  final calls = <String>[];

  /// On Android, every exit the system remembers.
  Object? answer;
  Completer<void>? heldAnswer;
  PlatformException? failure;

  /// Calls [method] on the app, as the iOS code does.
  Future<void> send(Object? arguments, {String method = CrashChannel.crash}) =>
      _messenger.handlePlatformMessage(
        CrashChannel.channel.name,
        CrashChannel.channel.codec.encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call.method);
    await heldAnswer?.future;
    if (failure case final failure?) throw failure;
    return answer;
  }
}

/// What the Android code sends about one crash.
Map<String, Object?> androidCrash(
  DateTime time, {
  int? signal,
  bool isCurrentBuild = true,
}) => {
  'time': time.millisecondsSinceEpoch,
  'signal': signal,
  'isCurrentBuild': isCurrentBuild,
};

/// What the iOS code sends about one crash.
Map<String, Object?> iosCrash(
  DateTime time, {
  int? signal = 11,
  String version = '1.0.0',
  String build = '3',
  String? callStack,
}) => {
  'time': time.millisecondsSinceEpoch,
  'signal': ?signal,
  'version': version,
  'build': build,
  'callStack': ?callStack,
};
