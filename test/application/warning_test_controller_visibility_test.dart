import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';

import 'warning_test_rig.dart';

void _inRig(void Function(WarningTestRig rig) body) =>
    fakeAsync((async) => body(WarningTestRig(async)));

const _ms = Duration(milliseconds: 1);

void main() {
  group('AC-19: coming back', () {
    for (final (label, away) in [
      ('at 4 s', const Duration(seconds: 4)),
      ('at 9.999 s', const Duration(seconds: 10) - _ms),
    ]) {
      test('$label is early: the test is cancelled once', () {
        _inRig((rig) {
          rig.sendAndHide(after: away);
          rig.visibility.show();
          rig.async.flushMicrotasks();

          expect(rig.controller.step, WarningTestStep.cameBackEarly);
          expect(rig.sender.cancels, 1);
          expect(rig.sender.pending, isNull);
        });
      });
    }

    for (final (label, away) in [
      ('exactly at 10 s', const Duration(seconds: 10)),
      ('after 30 s', const Duration(seconds: 30)),
    ]) {
      test('$label asks, with no cancel', () {
        _inRig((rig) {
          rig.sendAndHide(after: away);
          rig.visibility.show();

          expect(rig.controller.step, WarningTestStep.question);
          expect(rig.sender.cancels, 0);
        });
      });
    }
  });

  group('AC-20: an app still open', () {
    test('is stopped at due − 2 s, before the test can buzz', () {
      _inRig((rig) {
        rig
          ..send()
          ..elapse(const Duration(seconds: 8) - _ms);
        expect(rig.controller.step, WarningTestStep.waiting);
        expect(rig.sender.cancels, 0);

        rig.elapse(_ms);
        expect(rig.controller.step, WarningTestStep.appWasOpen);
        expect(rig.sender.cancels, 1);
        expect(rig.sender.pending, isNull);
      });
    });
  });

  test('AC-21: while hidden, nothing changes past due − 2 s, and hiding '
      'changes nothing', () {
    _inRig((rig) {
      rig.send();
      final notifications = rig.notifications;
      rig.visibility.hide();
      expect(rig.notifications, notifications);

      rig.elapse(const Duration(seconds: 9));
      expect(rig.controller.step, WarningTestStep.waiting);
      expect(rig.sender.cancels, 0);
    });
  });

  group('AC-22: stopping a waiting test', () {
    test('cancel stops the timer and goes back to the start', () {
      _inRig((rig) {
        rig.sendAndHide(after: const Duration(seconds: 2));
        unawaited(rig.controller.cancel());
        rig.async.flushMicrotasks();

        expect(rig.controller.step, WarningTestStep.start);
        expect(rig.sender.cancels, 1);
        expect(rig.async.periodicTimerCount, 0);
      });
    });

    test('dispose cancels the test, the timer and the visibility', () {
      _inRig((rig) {
        rig.sendAndHide(after: const Duration(seconds: 2));
        final notifications = rig.notifications;
        rig.controller.dispose();
        rig.async.flushMicrotasks();

        expect(rig.sender.cancels, 1);
        expect(rig.async.periodicTimerCount, 0);
        expect(rig.visibility.isDisposed, isTrue);
        rig.elapse(const Duration(seconds: 20));
        expect(rig.notifications, notifications);
      });
    });
  });

  test('AC-26: a send that finishes after dispose notifies nothing and '
      'cancels what it sent', () {
    _inRig((rig) {
      rig.sender.holdSends = true;
      unawaited(rig.controller.send());
      rig.async.flushMicrotasks();
      final notifications = rig.notifications;
      rig.controller.dispose();

      rig.sender.releaseSends();
      rig.async.flushMicrotasks();

      expect(rig.notifications, notifications);
      expect(rig.sender.pending, isNull);
      expect(rig.async.periodicTimerCount, 0);
    });
  });
}
