import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/reducible_animated_size.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'component_harness.dart';

const _box = Key('box');
final _resizer = find.byType(ReducibleAnimatedSize);

/// Pumps a [ReducibleAnimatedSize] over [AppMotion.move] around a box
/// [height] tall.
Future<void> _pump(WidgetTester tester, double height) => pumpComponent(
  tester,
  ReducibleAnimatedSize(
    duration: AppMotion.move,
    alignment: Alignment.topCenter,
    child: SizedBox(key: _box, width: 100, height: height),
  ),
);

double _height(WidgetTester tester) => tester.getSize(_resizer).height;

AnimatedSize _animatedSize(WidgetTester tester) =>
    tester.widget<AnimatedSize>(find.byType(AnimatedSize));

void main() {
  testWidgets('AC-1: it builds one AnimatedSize with the given settings', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const ReducibleAnimatedSize(
        duration: AppMotion.fade,
        alignment: Alignment.bottomCenter,
        curve: Curves.linear,
        clipBehavior: Clip.none,
        child: SizedBox(key: _box, height: 40),
      ),
    );

    expect(find.byType(AnimatedSize), findsOneWidget);
    final size = _animatedSize(tester);
    expect(size.duration, AppMotion.fade);
    expect(size.alignment, Alignment.bottomCenter);
    expect(size.curve, Curves.linear);
    expect(size.clipBehavior, Clip.none);
  });

  testWidgets('AC-2: a new height slides in over the duration', (tester) async {
    await _pump(tester, 40);
    await _pump(tester, 120);
    await tester.pump();

    await tester.pump(AppMotion.move ~/ 2);
    expect(_height(tester), inExclusiveRange(40, 120));

    await tester.pump(AppMotion.move ~/ 2);
    expect(_height(tester), 120);
  });

  testWidgets('AC-5: curve and clip default to standard and hard edge', (
    tester,
  ) async {
    await _pump(tester, 40);

    expect(_animatedSize(tester).curve, AppMotion.standard);
    expect(_animatedSize(tester).clipBehavior, Clip.hardEdge);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-3: with $name, the child is laid out directly', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _pump(tester, 40);

      expect(find.byType(AnimatedSize), findsNothing);
      expect(
        tester.widget<ReducibleAnimatedSize>(_resizer).child,
        tester.widget(find.byKey(_box)),
      );
      expect(_height(tester), 40);
    });

    testWidgets('AC-4: with $name, a new height applies in one frame', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _pump(tester, 0);

      for (final height in [80.0, 20.0, 0.0]) {
        await _pump(tester, height);

        expect(_height(tester), height);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('AC-6: reduce motion can switch at runtime, mid-animation', (
    tester,
  ) async {
    await _pump(tester, 40);
    await _pump(tester, 120);
    await tester.pump(AppMotion.move ~/ 2);

    for (final reduced in [true, false, true]) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduced);
      await tester.pump();

      expect(find.byKey(_box), findsOneWidget);
      expect(find.byType(AnimatedSize), reduced ? findsNothing : findsOne);
      expect(tester.takeException(), isNull);
    }
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pumpAndSettle();
    expect(_height(tester), 120);
  });
}
