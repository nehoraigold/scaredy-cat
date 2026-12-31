import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

import 'warning_test_rig.dart';

void _inRig(void Function(WarningTestRig rig) body) =>
    fakeAsync((async) => body(WarningTestRig(async)));

/// Drives a fresh rig to [step], with the app hidden throughout.
void _reach(WarningTestRig rig, WarningTestStep step) {
  switch (step) {
    case WarningTestStep.sendFailed:
      rig.sender.failSends = true;
      rig.send();
      rig.sender.failSends = false;
    case WarningTestStep.appWasOpen:
      rig
        ..send()
        ..elapse(const Duration(seconds: 9));
    case WarningTestStep.cameBackEarly:
      rig.sendAndHide(after: const Duration(seconds: 3));
      rig.visibility.show();
    case WarningTestStep.notFelt:
      rig.sendAndHide(after: const Duration(seconds: 11));
      rig.visibility.show();
      unawaited(rig.controller.answer(WarningTestResult.notFelt));
      rig.async.flushMicrotasks();
    default:
      break;
  }
  expect(rig.controller.step, step);
}

void main() {
  test('AC-17: send asks for a test 10 s from now and waits', () {
    _inRig((rig) {
      expect(rig.controller.step, WarningTestStep.start);
      rig.send();

      expect(rig.sender.sends, [WarningTestRig.dueAt]);
      expect(rig.controller.step, WarningTestStep.waiting);
      expect(rig.controller.secondsLeft, 10);
    });
  });

  group('AC-18: the countdown follows the wall clock', () {
    test('3 s later it shows 7', () {
      _inRig((rig) {
        rig.sendAndHide(after: const Duration(seconds: 3));

        expect(rig.controller.secondsLeft, 7);
      });
    });

    test('a 6 s jump with no ticks shows 4 at the next tick, not 9', () {
      _inRig((rig) {
        rig
          ..sendAndHide()
          ..sleep(const Duration(seconds: 5))
          ..elapse(const Duration(seconds: 1));

        expect(rig.controller.secondsLeft, 4);
      });
    });

    test('rounds up and never goes below 0', () {
      _inRig((rig) {
        rig
          ..sendAndHide()
          ..sleep(const Duration(milliseconds: 500))
          ..elapse(const Duration(seconds: 1));
        expect(rig.controller.secondsLeft, 9);

        rig.elapse(const Duration(seconds: 20));
        expect(rig.controller.secondsLeft, 0);
      });
    });
  });

  test('AC-24: a failed send shows sendFailed with no countdown, and a '
      'later send can succeed', () {
    _inRig((rig) {
      _reach(rig, WarningTestStep.sendFailed);
      expect(rig.controller.secondsLeft, 0);
      final notifications = rig.notifications;
      rig.elapse(const Duration(seconds: 5));
      expect(rig.notifications, notifications);

      rig.send();
      expect(rig.controller.step, WarningTestStep.waiting);
    });
  });

  group('AC-25: sending again', () {
    for (final step in [
      WarningTestStep.notFelt,
      WarningTestStep.appWasOpen,
      WarningTestStep.cameBackEarly,
      WarningTestStep.sendFailed,
    ]) {
      test('from $step starts a fresh 10 s', () {
        _inRig((rig) {
          _reach(rig, step);
          final sentAt = rig.now();
          rig.send();

          expect(
            rig.sender.sends.last,
            sentAt.add(const Duration(seconds: 10)),
          );
          expect(rig.controller.step, WarningTestStep.waiting);
          expect(rig.controller.secondsLeft, 10);
        });
      });
    }

    test('a second send while the first is in flight sends once', () {
      _inRig((rig) {
        rig.sender.holdSends = true;
        unawaited(rig.controller.send());
        unawaited(rig.controller.send());
        rig.sender.releaseSends();
        rig.async.flushMicrotasks();

        expect(rig.sender.sends, hasLength(1));
        expect(rig.controller.step, WarningTestStep.waiting);
      });
    });

    test('cancel then send ends waiting with one pending test', () {
      _inRig((rig) {
        rig.send();
        unawaited(rig.controller.cancel());
        unawaited(rig.controller.send());
        rig.async.flushMicrotasks();

        expect(rig.controller.step, WarningTestStep.waiting);
        expect(rig.sender.pending, isNotNull);
        expect(rig.sender.sends, hasLength(2));
      });
    });
  });

  test('AC-27: secondsLeft is 0 outside waiting, and answer outside '
      'question is ignored', () {
    _inRig((rig) {
      expect(rig.controller.secondsLeft, 0);
      unawaited(rig.controller.answer(WarningTestResult.feltOnPhone));
      rig.send();
      unawaited(rig.controller.answer(WarningTestResult.feltOnPhone));
      rig.async.flushMicrotasks();

      expect(rig.controller.step, WarningTestStep.waiting);
      expect(rig.result.result, WarningTestResult.notTested);
      unawaited(rig.controller.cancel());
      expect(rig.controller.secondsLeft, 0);
    });
  });
}
