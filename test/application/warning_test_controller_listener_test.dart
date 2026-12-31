import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';

import 'warning_test_rig.dart';

typedef _Seen = (WarningTestStep step, int secondsLeft);

/// Runs [body] with a rig and what a listener reads at each notification.
void _listening(void Function(WarningTestRig rig, List<_Seen> seen) body) =>
    fakeAsync((async) {
      final rig = WarningTestRig(async);
      final seen = <_Seen>[];
      final controller = rig.controller;
      controller.addListener(
        () => seen.add((controller.step, controller.secondsLeft)),
      );
      body(rig, seen);
    });

List<_Seen> _waitingFrom10To(int last) => [
  for (var left = 10; left >= last; left--) (WarningTestStep.waiting, left),
];

void main() {
  group('AC-13: a listener sees each step with its own seconds left', () {
    test('when the app stays open', () {
      _listening((rig, seen) {
        rig
          ..send()
          ..elapse(const Duration(seconds: 30));

        expect(seen, [..._waitingFrom10To(3), (WarningTestStep.appWasOpen, 0)]);
        expect(rig.async.periodicTimerCount, 0);
      });
    });

    test('when the app is hidden for 30 s, then shown', () {
      _listening((rig, seen) {
        rig.sendAndHide(after: const Duration(seconds: 30));
        expect(seen, _waitingFrom10To(0));

        seen.clear();
        rig.visibility.show();
        expect(seen, [(WarningTestStep.question, 0)]);
        expect(rig.async.periodicTimerCount, 0);
      });
    });

    test('when it is cancelled twice in a row', () {
      _listening((rig, seen) {
        rig.send();
        unawaited(rig.controller.cancel());
        unawaited(rig.controller.cancel());
        rig.async.flushMicrotasks();

        expect(seen, [..._waitingFrom10To(10), (WarningTestStep.start, 0)]);
        expect(rig.sender.cancels, 1);
        expect(rig.async.periodicTimerCount, 0);
      });
    });
  });
}
