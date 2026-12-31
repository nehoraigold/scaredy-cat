import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/sleep_aware_stopwatch.dart';

import '../fakes/fake_device_time.dart';

void _inFakeTime(
  void Function(
    FakeAsync async,
    FakeDeviceTime device,
    SleepAwareStopwatch stopwatch,
  )
  body,
) {
  fakeAsync((async) {
    final device = FakeDeviceTime();
    body(async, device, device.stopwatch());
  });
}

const _second = Duration(seconds: 1);
const _minute = Duration(minutes: 1);

void main() {
  test('AC-3a: time the device slept while running is counted', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      async.elapse(_second);
      device.sleep(_minute * 10 - _second);

      expect(stopwatch.elapsed, _minute * 10);
      expect(stopwatch.isRunning, isTrue);
    });
  });

  test('AC-3a: sleep is counted once, and time keeps running after it', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      device.sleep(_minute);
      expect(stopwatch.elapsed, _minute);

      async.elapse(_second);
      expect(stopwatch.elapsed, _minute + _second);
    });
  });

  test('AC-3a: sleep just before a stop still counts', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      device.sleep(_minute);
      stopwatch.stop();

      expect(stopwatch.elapsed, _minute);
      expect(stopwatch.isRunning, isFalse);
    });
  });

  test('AC-4a: time while stopped is not counted, awake or asleep', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      async.elapse(_second * 2);
      stopwatch.stop();
      async.elapse(_minute * 5);
      device.sleep(_minute * 5);

      stopwatch.start();
      async.elapse(_second);

      expect(stopwatch.elapsed, _second * 3);
    });
  });

  test('AC-8: a wall clock set back never decreases elapsed', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      async.elapse(_second * 5);
      final before = stopwatch.elapsed;

      device.setWallClockBy(-_minute);
      expect(stopwatch.elapsed, before);

      async.elapse(_second);
      expect(stopwatch.elapsed, before + _second);
    });
  });

  test('AC-9: wall-clock drift under the 1 s threshold is not added', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      async.elapse(_second);
      device.sleep(const Duration(milliseconds: 200));

      expect(stopwatch.elapsed, _second);
    });
  });

  test('AC-10: reset after a sleep gap clears everything', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch.start();
      device.sleep(_minute);
      expect(stopwatch.elapsed, _minute);

      stopwatch
        ..stop()
        ..reset();
      expect(stopwatch.elapsed, Duration.zero);

      stopwatch.start();
      async.elapse(_second);
      expect(stopwatch.elapsed, _second);
    });
  });

  test('start and stop are harmless when repeated', () {
    _inFakeTime((async, device, stopwatch) {
      stopwatch
        ..stop()
        ..start();
      async.elapse(_second);
      stopwatch.start();
      async.elapse(_second);
      stopwatch
        ..stop()
        ..stop();

      expect(stopwatch.elapsed, _second * 2);
    });
  });

  test('the default stopwatch measures real time from zero', () {
    final stopwatch = SleepAwareStopwatch();

    expect(stopwatch.isRunning, isFalse);
    expect(stopwatch.elapsed, Duration.zero);
  });
}
