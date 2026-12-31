import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'screen_slide_harness.dart';

const _child = SizedBox.square(key: pageKey, dimension: 10);

Future<AnimationController> _pump(
  WidgetTester tester, {
  required bool slidesOut,
  bool isTracking = false,
}) async {
  final controller = AnimationController(
    vsync: tester,
    duration: AppMotion.screenEnter,
    reverseDuration: AppMotion.fade,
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
            slidesOut: slidesOut,
            child: _child,
          ),
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  testWidgets('AC-6: with slidesOut false, leaving only fades', (tester) async {
    final controller = await _pump(tester, slidesOut: false);

    unawaited(controller.reverse());
    await tester.pump();
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(AppMotion.fade ~/ 4);
      expect(slideOffset(tester, page), 0);
    }
    expect(slideOpacity(tester, page), 0);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-6: with slidesOut false, entering still slides', (
    tester,
  ) async {
    final controller = await _pump(tester, slidesOut: false);

    controller.value = 0;
    unawaited(controller.forward());
    await tester.pump();
    expect(slideOffset(tester, page), AppMotion.slideOffset);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-8: while tracking, opacity and offset follow the value '
      'linearly', (tester) async {
    final controller = await _pump(tester, slidesOut: true, isTracking: true);

    controller.value = 0.25;
    await tester.pump();

    expect(slideOpacity(tester, page), 0.25);
    expect(slideOffset(tester, page), 0.75 * AppMotion.slideOffset);
  });
}
