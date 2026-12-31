import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

import '../fakes/in_memory_preference_store.dart';
import 'warning_test_rig.dart';

WarningTestRig _asking(FakeAsync async, [InMemoryPreferenceStore? store]) {
  final rig = WarningTestRig(async, store: store)
    ..sendAndHide(after: const Duration(seconds: 12));
  rig.visibility.show();
  return rig;
}

void main() {
  group('AC-30: givenAnswer', () {
    test('is notTested before any answer', () {
      fakeAsync((async) {
        final rig = _asking(async);

        expect(rig.controller.givenAnswer, WarningTestResult.notTested);
      });
    });

    for (final result in [
      WarningTestResult.feltOnPhone,
      WarningTestResult.feltOnWatch,
      WarningTestResult.notFelt,
    ]) {
      test('is $result once answered', () {
        fakeAsync((async) {
          final rig = _asking(async);
          unawaited(rig.controller.answer(result));
          async.flushMicrotasks();

          expect(rig.controller.givenAnswer, result);
        });
      });
    }

    test('keeps the answer when its save fails and the saved one reverts', () {
      fakeAsync((async) {
        final store = InMemoryPreferenceStore()..failWrites = true;
        final rig = _asking(async, store);
        unawaited(rig.controller.answer(WarningTestResult.feltOnWatch));
        async.flushMicrotasks();

        expect(rig.result.result, WarningTestResult.notTested);
        expect(rig.controller.givenAnswer, WarningTestResult.feltOnWatch);
      });
    });

    test('ignores an answer outside the question', () {
      fakeAsync((async) {
        final rig = WarningTestRig(async);
        unawaited(rig.controller.answer(WarningTestResult.feltOnPhone));
        async.flushMicrotasks();

        expect(rig.controller.givenAnswer, WarningTestResult.notTested);
      });
    });
  });
}
