import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_use.dart';

import '../fakes/move_lifecycle.dart';

void main() {
  group('#419 AC-2: LifecycleAppUse', () {
    testWidgets('before any state is reported the app is in use', (
      tester,
    ) async {
      tester.binding.resetInternalState();
      final appUse = LifecycleAppUse(binding: tester.binding);
      addTearDown(appUse.dispose);

      expect(tester.binding.lifecycleState, isNull);
      expect(appUse.isInUse, isTrue);
    });

    for (final state in AppLifecycleState.values) {
      final isInUse = state == AppLifecycleState.resumed;

      testWidgets('starting $state is in use: $isInUse', (tester) async {
        moveLifecycleTo(tester, state);
        final appUse = LifecycleAppUse(binding: tester.binding);
        addTearDown(appUse.dispose);

        expect(appUse.isInUse, isInUse);
      });

      testWidgets('moving to $state is in use: $isInUse', (tester) async {
        moveLifecycleTo(tester, AppLifecycleState.resumed);
        final appUse = LifecycleAppUse(binding: tester.binding);
        addTearDown(appUse.dispose);

        moveLifecycleTo(tester, state);

        expect(appUse.isInUse, isInUse);
      });
    }

    testWidgets('the listener hears only a changed answer', (tester) async {
      moveLifecycleTo(tester, AppLifecycleState.resumed);
      final appUse = LifecycleAppUse(binding: tester.binding);
      addTearDown(appUse.dispose);
      final heard = <bool>[];
      appUse.onChanged = () => heard.add(appUse.isInUse);

      moveLifecycleTo(tester, AppLifecycleState.paused);
      expect(heard, [false]);

      moveLifecycleTo(tester, AppLifecycleState.inactive);
      expect(heard, [false]);

      moveLifecycleTo(tester, AppLifecycleState.resumed);
      expect(heard, [false, true]);
    });

    testWidgets('dispose stops the callbacks', (tester) async {
      moveLifecycleTo(tester, AppLifecycleState.resumed);
      final appUse = LifecycleAppUse(binding: tester.binding);
      var changes = 0;
      appUse
        ..onChanged = (() => changes++)
        ..dispose();

      moveLifecycleTo(tester, AppLifecycleState.inactive);

      expect(changes, 0);
    });
  });
}
