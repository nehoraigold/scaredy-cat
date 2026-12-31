import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/timer_playback_clock.dart';

import '../fakes/fake_device_time.dart';

const _interval = Duration(milliseconds: 250);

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

Duration _seconds(int value) => Duration(seconds: value);

void main() {
  test('E-7: seekTo sets elapsed, and time keeps running from there', () {
    _inFakeTime((async, playbackClock) {
      playbackClock.start();
      async.elapse(_seconds(5));

      playbackClock.seekTo(_seconds(60));
      expect(playbackClock.elapsed, _seconds(60));
      expect(playbackClock.isRunning, isTrue);

      async.elapse(_seconds(2));
      expect(playbackClock.elapsed, _seconds(62));
    });
  });

  test('E-7: seekTo back in time, then elapsed only grows', () {
    _inFakeTime((async, playbackClock) {
      playbackClock.start();
      async.elapse(_seconds(30));

      playbackClock.seekTo(_seconds(10));
      final readings = <Duration>[];
      for (var i = 0; i < 4; i++) {
        async.elapse(_interval);
        readings.add(playbackClock.elapsed);
      }

      expect(readings.first, _seconds(10) + _interval);
      for (var i = 1; i < readings.length; i++) {
        expect(readings[i], greaterThan(readings[i - 1]));
      }
    });
  });

  test('E-7: seekTo while paused keeps it paused and survives a resume', () {
    _inFakeTime((async, playbackClock) {
      playbackClock.start();
      async.elapse(_seconds(5));
      playbackClock
        ..pause()
        ..seekTo(_seconds(40));
      async.elapse(_seconds(10));

      expect(playbackClock.isRunning, isFalse);
      expect(playbackClock.elapsed, _seconds(40));

      playbackClock.start();
      async.elapse(_seconds(1));
      expect(playbackClock.elapsed, _seconds(41));
    });
  });

  test('E-7: reset clears the seek offset', () {
    _inFakeTime((async, playbackClock) {
      playbackClock
        ..seekTo(_seconds(40))
        ..reset();

      expect(playbackClock.elapsed, Duration.zero);
      playbackClock.start();
      async.elapse(_seconds(1));
      expect(playbackClock.elapsed, _seconds(1));
    });
  });

  test('E-7: seekTo emits no tick and rejects a negative position', () {
    _inFakeTime((async, playbackClock) {
      final ticks = <Duration>[];
      playbackClock.ticks.listen(ticks.add);

      playbackClock.seekTo(_seconds(20));
      async.flushMicrotasks();

      expect(ticks, isEmpty);
      expect(
        () => playbackClock.seekTo(const Duration(microseconds: -1)),
        throwsArgumentError,
      );
      expect(playbackClock.elapsed, _seconds(20));
    });
  });
}
