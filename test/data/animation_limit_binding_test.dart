import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/animation_limit_test_binding.dart';
import '../fakes/reduce_motion_settings.dart';

const _designed = Duration(milliseconds: 400);

void _setPhone(WidgetTester tester, {required bool removesAnimations}) =>
    useReduceMotionSetting(
      tester,
      FakeAccessibilityFeatures(disableAnimations: removesAnimations),
    );

/// Starts a plain controller of [_designed] length.
Future<AnimationController> _startController(WidgetTester tester) async {
  final controller = AnimationController(vsync: tester, duration: _designed);
  addTearDown(controller.dispose);
  unawaited(controller.forward());
  await tester.pump();
  return controller;
}

void main() {
  final binding = AnimationLimitTestBinding();

  for (final removes in [false, true]) {
    testWidgets('#555 AC-20: with the phone removing animations $removes, the '
        'limit follows it until lifted, and again once applied', (
      tester,
    ) async {
      addTearDown(binding.apply);
      _setPhone(tester, removesAnimations: removes);
      expect(binding.disableAnimations, removes, reason: 'before any call');
      binding.apply();
      expect(binding.disableAnimations, removes, reason: 'applied');

      binding.lift();
      expect(binding.disableAnimations, isFalse, reason: 'lifted');
      _setPhone(tester, removesAnimations: !removes);
      expect(binding.disableAnimations, isFalse, reason: 'the phone changed');

      binding.apply();
      expect(binding.disableAnimations, !removes, reason: 'applied again');
      _setPhone(tester, removesAnimations: removes);
      expect(binding.disableAnimations, removes, reason: 'changed again');
    });
  }

  testWidgets('#555 AC-20: with the phone on, a plain controller takes its '
      'whole length once lifted, and a twentieth once applied again', (
    tester,
  ) async {
    addTearDown(binding.apply);
    _setPhone(tester, removesAnimations: true);

    binding.lift();
    final lifted = await _startController(tester);
    await tester.pump(_designed ~/ 2);
    expect(lifted.value, closeTo(0.5, 0.01));
    await tester.pumpAndSettle();

    binding.apply();
    final applied = await _startController(tester);
    await tester.pump(const Duration(milliseconds: 25));
    expect(applied.isCompleted, isTrue);
  });
}
