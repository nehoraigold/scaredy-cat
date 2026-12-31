import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/haptics/platform_haptic_device.dart';

const _vibrate = 'HapticFeedback.vibrate';

const _android = PlatformHapticDevice(
  platform: TargetPlatform.android,
  isWeb: false,
);

void _handlePlatformCalls(Future<Object?>? Function(MethodCall) handler) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, handler);
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PD-1: isUnavailable follows the platform table', () {
    const unavailable = {
      (TargetPlatform.windows, false): true,
      (TargetPlatform.windows, true): true,
      (TargetPlatform.linux, false): true,
      (TargetPlatform.linux, true): true,
      (TargetPlatform.macOS, false): true,
      (TargetPlatform.macOS, true): true,
      (TargetPlatform.iOS, false): false,
      (TargetPlatform.iOS, true): true,
      (TargetPlatform.android, false): false,
      (TargetPlatform.android, true): false,
      (TargetPlatform.fuchsia, false): false,
      (TargetPlatform.fuchsia, true): false,
    };
    for (final MapEntry(key: (platform, isWeb), value: expected)
        in unavailable.entries) {
      test('PD-1: ${platform.name}, web: $isWeb → $expected', () {
        final device = PlatformHapticDevice(platform: platform, isWeb: isWeb);

        expect(device.isUnavailable, expected);
      });
    }

    test('PD-1: the table covers every platform', () {
      final covered = unavailable.keys.map((key) => key.$1).toSet();

      expect(covered, TargetPlatform.values.toSet());
    });
  });

  test('vibrate sends one platform vibration', () async {
    final calls = <String>[];
    _handlePlatformCalls((call) async {
      calls.add(call.method);
      return null;
    });

    _android.vibrate();
    await pumpEventQueue();

    expect(calls, [_vibrate]);
  });

  test('PD-2: a failing platform call is reported, not thrown', () async {
    final reported = <FlutterErrorDetails>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = originalOnError);
    _handlePlatformCalls(
      (call) async => throw PlatformException(code: 'unsupported'),
    );

    expect(_android.vibrate, returnsNormally);
    await pumpEventQueue();

    expect(reported.single.exception, isA<PlatformException>());
    expect(reported.single.library, 'haptics');
    expect(reported.single.context.toString(), contains('vibrating'));
  });
}
