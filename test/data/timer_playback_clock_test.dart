import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/timer_playback_clock.dart';

import '../fakes/fake_device_time.dart';

const _interval = Duration(milliseconds: 250);

/// Runs [body] in fake time with a clock whose stopwatch fake time controls.
void _inFakeTime(
  void Function(FakeAsync async, TimerPlaybackClock playbackClock) body,
) {
  fakeAsync((async) {
    final playbackClock = TimerPlaybackClock(
      stopwatch: FakeDeviceTime().stopwatch(),
      tickInterval: _interval,
    );
    body(async, playbackClock);
    unawaited(playbackClock.dispose());
    async.flushMicrotasks();
  });
}

void main() {
  test('the default clock starts stopped at zero', () async {
    final playbackClock = TimerPlaybackClock();

    expect(playbackClock.elapsed, Duration.zero);
    expect(playbackClock.isRunning, isFalse);
    await playbackClock.dispose();
  });

  test('AC-27: elapsed follows running time', () {
    _inFakeTime((async, playbackClock) {
      playbackClock.start();
      async.elapse(const Duration(seconds: 3));

      expect(playbackClock.elapsed, const Duration(seconds: 3));
      expect(playbackClock.isRunning, isTrue);
    });
  });

  test('AC-28: paused time is excluded', () {
    _inFakeTime((async, playbackClock) {
      playbackClock.start();
      async.elapse(const Duration(seconds: 2));
      playbackClock.pause();
      async.elapse(const Duration(seconds: 10));
      playbackClock.start();
      async.elapse(const Duration(seconds: 1));

      expect(playbackClock.elapsed, const Duration(seconds: 3));
    });
  });

  test('AC-29: ticks carry elapsed time while running, none while paused', () {
    _inFakeTime((async, playbackClock) {
      final ticks = <Duration>[];
      playbackClock.ticks.listen(ticks.add);

      playbackClock.start();
      async.elapse(const Duration(seconds: 1));
      expect(ticks, [for (var i = 1; i <= 4; i++) _interval * i]);

      playbackClock.pause();
      async.elapse(const Duration(seconds: 5));
      expect(ticks, hasLength(4));
    });
  });

  test('AC-30: repeated start and pause when idle are harmless', () {
    _inFakeTime((async, playbackClock) {
      final ticks = <Duration>[];
      playbackClock.ticks.listen(ticks.add);

      playbackClock
        ..pause()
        ..start()
        ..start();
      async.elapse(const Duration(seconds: 1));

      expect(playbackClock.elapsed, const Duration(seconds: 1));
      expect(ticks, hasLength(4), reason: 'a second start adds no timer');
    });
  });

  test('AC-31: reset zeroes elapsed and stops the clock', () {
    _inFakeTime((async, playbackClock) {
      playbackClock.start();
      async.elapse(const Duration(seconds: 2));

      playbackClock.reset();

      expect(playbackClock.elapsed, Duration.zero);
      expect(playbackClock.isRunning, isFalse);
    });
  });

  test('AC-32: dispose closes the tick stream and leaves no timers', () {
    fakeAsync((async) {
      final playbackClock = TimerPlaybackClock(
        stopwatch: FakeDeviceTime().stopwatch(),
      );
      var isClosed = false;
      playbackClock.ticks.listen(null, onDone: () => isClosed = true);
      playbackClock.start();

      unawaited(playbackClock.dispose());
      async.flushMicrotasks();

      expect(isClosed, isTrue);
      expect(async.pendingTimers, isEmpty);
    });
  });
}
