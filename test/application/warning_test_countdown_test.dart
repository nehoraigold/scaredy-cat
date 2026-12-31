import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_countdown.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_deadline.dart';

const _second = Duration(seconds: 1);
const _ms = Duration(milliseconds: 1);
const _length = Duration(seconds: 10);
const _lead = Duration(seconds: 2);

/// A countdown on fake_async time that records each tick's secondChanged.
class _Rig {
  _Rig(this.async) {
    countdown = WarningTestCountdown(
      now: _now,
      onTick: ({required secondChanged}) {
        ticks.add(secondChanged);
        onTick?.call();
      },
    );
  }

  static final _start = DateTime.utc(2026, 12, 29, 20);

  final FakeAsync async;
  late final WarningTestCountdown countdown;
  final ticks = <bool>[];
  void Function()? onTick;
  Duration _jumped = Duration.zero;

  DateTime _now() => async.getClock(_start).now().add(_jumped);

  /// Moves the wall clock, either way, without firing timers.
  void jump(Duration by) => _jumped += by;

  /// Starts with the deadline [_length] from now.
  void start() => countdown.start(WarningTestDeadline(_now().add(_length)));

  void expectStopped() {
    expect(async.periodicTimerCount, 0);
    expect(countdown.secondsLeft, 0);
    expect(countdown.hasPassed, isFalse);
    expect(countdown.isWithin(const Duration(hours: 1)), isFalse);
  }
}

void _inRig(void Function(_Rig rig) body) =>
    fakeAsync((async) => body(_Rig(async)));

void main() {
  group('AC-5:', () {
    test('a new countdown is stopped', () {
      _inRig((rig) => rig.expectStopped());
    });

    test('starting shows the full time at once, then ticks each second', () {
      _inRig((rig) {
        rig.start();
        expect(rig.countdown.secondsLeft, 10);
        expect(rig.ticks, isEmpty);
        expect(rig.async.periodicTimerCount, 1);

        rig.async.elapse(_second);
        expect(rig.ticks, [true]);
        expect(rig.countdown.secondsLeft, 9);
      });
    });
  });

  group('AC-6: the countdown follows the wall clock', () {
    test('a 5 s jump and one tick leave 4 s', () {
      _inRig((rig) {
        rig
          ..start()
          ..jump(const Duration(seconds: 5));
        rig.async.elapse(_second);

        expect(rig.countdown.secondsLeft, 4);
        expect(rig.ticks, [true]);
      });
    });

    test('a tick on the same second still reports, as unchanged', () {
      _inRig((rig) {
        rig
          ..start()
          ..jump(-_second);
        rig.async.elapse(_second);

        expect(rig.countdown.secondsLeft, 10);
        expect(rig.ticks, [false]);
      });
    });
  });

  group('AC-7: boundaries', () {
    test('isWithin turns true exactly the lead before the deadline', () {
      _inRig((rig) {
        rig
          ..start()
          ..jump(_length - _lead - _ms);
        expect(rig.countdown.isWithin(_lead), isFalse);

        rig.jump(_ms);
        expect(rig.countdown.isWithin(_lead), isTrue);
      });
    });

    test('hasPassed turns true exactly at the deadline', () {
      _inRig((rig) {
        rig
          ..start()
          ..jump(_length - _ms);
        expect(rig.countdown.hasPassed, isFalse);

        rig.jump(_ms);
        expect(rig.countdown.hasPassed, isTrue);
      });
    });

    test('after the deadline it stays at 0 and ticks report no change', () {
      _inRig((rig) {
        rig.start();
        rig.async.elapse(_length);
        expect(rig.countdown.secondsLeft, 0);
        rig.ticks.clear();

        rig.async.elapse(_second * 3);
        expect(rig.countdown.secondsLeft, 0);
        expect(rig.ticks, [false, false, false]);
      });
    });
  });

  group('AC-8: stopping', () {
    test('ends the countdown, and a second stop is harmless', () {
      _inRig((rig) {
        rig.start();
        rig.async.elapse(_second);
        rig.countdown.stop();
        rig.expectStopped();

        rig.countdown.stop();
        rig.async.elapse(_length);
        rig.expectStopped();
        expect(rig.ticks, hasLength(1));
      });
    });

    test('works from inside onTick', () {
      _inRig((rig) {
        rig
          ..onTick = rig.countdown.stop
          ..start();
        rig.async.elapse(_length);

        rig.expectStopped();
        expect(rig.ticks, hasLength(1));
      });
    });

    test('lets it start again, with one timer', () {
      _inRig((rig) {
        rig.start();
        rig.async.elapse(_second * 3);
        rig.countdown.stop();

        rig.start();
        expect(rig.countdown.secondsLeft, 10);
        expect(rig.async.periodicTimerCount, 1);
      });
    });
  });

  test('starting again while running replaces the countdown', () {
    _inRig((rig) {
      rig.start();
      rig.async.elapse(_second * 3);

      rig.start();
      expect(rig.countdown.secondsLeft, 10);
      expect(rig.async.periodicTimerCount, 1);
    });
  });
}
