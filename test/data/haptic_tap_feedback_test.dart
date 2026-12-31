import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/haptics/haptic_jump_scare_alert.dart';
import 'package:scaredy_cat/data/haptics/haptic_tap_feedback.dart';
import 'package:scaredy_cat/data/haptics/platform_haptic_device.dart';

import '../fakes/scare_at.dart';

const _feedback = HapticTapFeedback();

/// Records the arguments of every haptic call: a `HapticFeedbackType` name,
/// or null for the plain vibration.
List<Object?> _recordHaptics() {
  final haptics = <Object?>[];
  _handlePlatformCalls((call) async {
    if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
    return null;
  });
  return haptics;
}

void _handlePlatformCalls(Future<Object?>? Function(MethodCall) handler) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, handler);
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

List<FlutterErrorDetails> _captureReports() {
  final reported = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = reported.add;
  addTearDown(() => FlutterError.onError = originalOnError);
  return reported;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'AC-9: a tap sends one light impact, never the plain vibration',
    () async {
      final haptics = _recordHaptics();

      _feedback.confirmTap();
      await pumpEventQueue();

      expect(haptics, ['HapticFeedbackType.lightImpact']);
    },
  );

  test('AC-9: the scare alert still sends the plain vibration', () async {
    final haptics = _recordHaptics();
    const device = PlatformHapticDevice(
      platform: TargetPlatform.android,
      isWeb: false,
    );

    const HapticJumpScareAlert(device).warn(scareAt(seconds(5)));
    await pumpEventQueue();

    expect(haptics, [null]);
  });

  test('EC-1: a failing platform call is reported, not thrown', () async {
    final reported = _captureReports();
    _handlePlatformCalls(
      (call) async => throw PlatformException(code: 'unsupported'),
    );

    expect(_feedback.confirmTap, returnsNormally);
    await pumpEventQueue();

    final report = reported.single;
    expect(report.exception, isA<PlatformException>());
    expect(report.library, 'haptics');
    expect(report.context.toString(), contains('confirming a tap'));
  });
}
