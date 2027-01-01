import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'screen_slide_harness.dart';

const _child = SizedBox.square(key: pageKey, dimension: 10);

Future<AnimationController> _pump(
  WidgetTester tester, {
  bool isTracking = false,
}) async {
  final controller = AnimationController(
    vsync: tester,
    duration: AppMotion.screenEnter,
    reverseDuration: AppMotion.screenExit,
    value: 1,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: AnimatedBuilder(
          animation: controller,
          builder: (_, _) => ScreenSlideTransition(
            animation: controller,
            isTracking: isTracking,
            child: _child,
          ),
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  testWidgets('AC-6: entering slides in from the offset', (tester) async {
    final controller = await _pump(tester);

    controller.value = 0;
    unawaited(controller.forward());
    await tester.pump();
    expect(slideOffset(tester, page), AppMotion.slideOffset);
    await tester.pumpAndSettle();
    expect(slideOffset(tester, page), 0);
  });

  testWidgets('AC-8: while tracking, opacity and offset follow the value '
      'linearly', (tester) async {
    final controller = await _pump(tester, isTracking: true);

    controller.value = 0.25;
    await tester.pump();

    expect(slideOpacity(tester, page), 0.25);
    expect(slideOffset(tester, page), 0.75 * AppMotion.slideOffset);
  });
}
