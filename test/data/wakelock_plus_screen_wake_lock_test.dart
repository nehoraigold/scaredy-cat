import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/wakelock_plus_screen_wake_lock.dart';

List<FlutterErrorDetails> _captureReports() {
  final reported = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = reported.add;
  addTearDown(() => FlutterError.onError = originalOnError);
  return reported;
}

void main() {
  test('E-8: each call passes enable true or false to toggle', () async {
    final toggled = <bool>[];
    final lock = WakelockPlusScreenWakeLock(
      toggle: ({required enable}) async => toggled.add(enable),
    );

    lock
      ..keepScreenOn()
      ..allowScreenSleep();
    await pumpEventQueue();

    expect(toggled, [true, false]);
  });

  test('E-8: a failed future is reported, not rethrown', () async {
    final reported = _captureReports();
    final lock = WakelockPlusScreenWakeLock(
      toggle: ({required enable}) => Future.error(StateError('no lock')),
    );

    lock.keepScreenOn();
    await pumpEventQueue();

    final report = reported.single;
    expect(report.exception, isA<StateError>());
    expect(report.library, 'wake lock');
    expect(report.context.toString(), contains('keeping the screen on'));
  });

  test('E-8: a toggle that throws at once is reported, not rethrown', () async {
    final reported = _captureReports();
    final lock = WakelockPlusScreenWakeLock(
      toggle: ({required enable}) => throw UnsupportedError('no API'),
    );

    lock.allowScreenSleep();
    await pumpEventQueue();

    expect(reported.single.exception, isA<UnsupportedError>());
    expect(
      reported.single.context.toString(),
      contains('letting the screen sleep'),
    );
  });
}
