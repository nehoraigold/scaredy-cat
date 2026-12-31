import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/timer_playback_clock.dart';

import '../fakes/fake_device_time.dart';

const _interval = Duration(milliseconds: 250);
const _minute = Duration(minutes: 1);

void _inFakeTime(
  void Function(
    FakeAsync async,
    FakeDeviceTime device,
    TimerPlaybackClock playbackClock,
  )
  body,
) {
  fakeAsync((async) {
    final device = FakeDeviceTime();
    final playbackClock = TimerPlaybackClock(
      stopwatch: device.stopwatch(),
      tickInterval: _interval,
    );
    body(async, device, playbackClock);
    unawaited(playbackClock.dispose());
    async.flushMicrotasks();
  });
}

void main() {
  test(
    'AC-3b: after a sleep gap, elapsed and the next tick show real time',
    () {
      _inFakeTime((async, device, playbackClock) {
        final ticks = <Duration>[];
        playbackClock.ticks.listen(ticks.add);
        playbackClock.start();
        async.elapse(_interval);

        device.sleep(_minute * 10);
        expect(playbackClock.elapsed, _minute * 10 + _interval);

        async.elapse(_interval);
        expect(ticks.last, _minute * 10 + _interval * 2);
      });
    },
  );

  test('AC-10: a seek after a sleep gap keeps the offset correct', () {
    _inFakeTime((async, device, playbackClock) {
      playbackClock.start();
      device.sleep(_minute * 10);
      expect(playbackClock.elapsed, _minute * 10);

      playbackClock.seekTo(_minute * 2);
      expect(playbackClock.elapsed, _minute * 2);

      async.elapse(const Duration(seconds: 1));
      expect(playbackClock.elapsed, _minute * 2 + const Duration(seconds: 1));
    });
  });

  test('AC-10: reset after a sleep gap zeroes elapsed', () {
    _inFakeTime((async, device, playbackClock) {
      playbackClock.start();
      device.sleep(_minute * 10);

      playbackClock.reset();

      expect(playbackClock.elapsed, Duration.zero);
      expect(playbackClock.isRunning, isFalse);
    });
  });

  test('AC-4a: sleep while paused is not counted', () {
    _inFakeTime((async, device, playbackClock) {
      playbackClock.start();
      async.elapse(const Duration(seconds: 2));
      playbackClock.pause();
      device.sleep(_minute * 5);

      playbackClock.start();
      async.elapse(const Duration(seconds: 1));

      expect(playbackClock.elapsed, const Duration(seconds: 3));
    });
  });
}
