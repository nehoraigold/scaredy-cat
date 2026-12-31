import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_visibility.dart';

import '../fakes/move_lifecycle.dart';

void main() {
  group('AC-21: LifecycleAppVisibility', () {
    test('a state not yet reported counts as visible', () {
      expect(LifecycleAppVisibility.isShown(null), isTrue);
      expect(
        LifecycleAppVisibility.isShown(AppLifecycleState.detached),
        isFalse,
      );
    });

    const visibleAtStart = {
      AppLifecycleState.resumed: true,
      AppLifecycleState.inactive: true,
      AppLifecycleState.hidden: false,
      AppLifecycleState.paused: false,
    };
    for (final MapEntry(key: state, value: isVisible)
        in visibleAtStart.entries) {
      testWidgets('starting $state is visible: $isVisible', (tester) async {
        moveLifecycleTo(tester, state);
        final visibility = LifecycleAppVisibility(binding: tester.binding);
        addTearDown(visibility.dispose);

        expect(visibility.isVisible, isVisible);
      });
    }

    testWidgets('hiding and showing tell the listener', (tester) async {
      moveLifecycleTo(tester, AppLifecycleState.resumed);
      final visibility = LifecycleAppVisibility(binding: tester.binding);
      addTearDown(visibility.dispose);
      final seen = <bool>[];
      visibility.onChanged = () => seen.add(visibility.isVisible);

      moveLifecycleTo(tester, AppLifecycleState.hidden);
      moveLifecycleTo(tester, AppLifecycleState.resumed);

      expect(seen, [false, true]);
    });

    testWidgets('inactive alone, as under Control Center, stays visible', (
      tester,
    ) async {
      moveLifecycleTo(tester, AppLifecycleState.resumed);
      final visibility = LifecycleAppVisibility(binding: tester.binding);
      addTearDown(visibility.dispose);
      var changes = 0;
      visibility.onChanged = () => changes++;

      moveLifecycleTo(tester, AppLifecycleState.inactive);

      expect(visibility.isVisible, isTrue);
      expect(changes, 0);
    });

    testWidgets('dispose stops the callbacks', (tester) async {
      moveLifecycleTo(tester, AppLifecycleState.resumed);
      final visibility = LifecycleAppVisibility(binding: tester.binding);
      var changes = 0;
      visibility.onChanged = () => changes++;
      visibility.dispose();

      moveLifecycleTo(tester, AppLifecycleState.hidden);

      expect(changes, 0);
    });
  });
}
