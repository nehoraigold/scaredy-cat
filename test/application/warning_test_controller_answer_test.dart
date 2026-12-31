import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

import '../fakes/in_memory_preference_store.dart';
import 'warning_test_rig.dart';

/// A rig whose test has come due while the app was hidden, so it asks.
WarningTestRig _asking(FakeAsync async, [InMemoryPreferenceStore? store]) {
  final rig = WarningTestRig(async, store: store)
    ..sendAndHide(after: const Duration(seconds: 12));
  rig.visibility.show();
  expect(rig.controller.step, WarningTestStep.question);
  return rig;
}

void _answer(WarningTestRig rig, WarningTestResult result) {
  unawaited(rig.controller.answer(result));
  rig.async.flushMicrotasks();
}

void main() {
  group('AC-23: answering', () {
    for (final (result, step) in [
      (WarningTestResult.feltOnPhone, WarningTestStep.felt),
      (WarningTestResult.feltOnWatch, WarningTestStep.felt),
      (WarningTestResult.notFelt, WarningTestStep.notFelt),
    ]) {
      test('$result moves to $step and is saved', () {
        fakeAsync((async) {
          final store = InMemoryPreferenceStore();
          final rig = _asking(async, store);
          _answer(rig, result);

          expect(rig.controller.step, step);
          expect(rig.result.result, result);
          expect(rig.saveStatus.hasFailed, isFalse);
          final reloaded = WarningTestResultPreference(store);
          unawaited(reloaded.load());
          async.flushMicrotasks();
          expect(reloaded.result, result);
        });
      });
    }

    test('notTested is not an answer', () {
      fakeAsync((async) {
        final rig = _asking(async);
        _answer(rig, WarningTestResult.notTested);

        expect(rig.controller.step, WarningTestStep.question);
      });
    });
  });

  test('AC-16: a failed save reverts the result and reports it, and the '
      'step still moves on', () {
    fakeAsync((async) {
      final store = InMemoryPreferenceStore();
      final rig = _asking(async, store);
      unawaited(rig.result.recordResult(WarningTestResult.notFelt));
      async.flushMicrotasks();
      store.failWrites = true;

      _answer(rig, WarningTestResult.feltOnWatch);

      expect(rig.controller.step, WarningTestStep.felt);
      expect(rig.result.result, WarningTestResult.notFelt);
      expect(rig.saveStatus.hasFailed, isTrue);
    });
  });
}
