import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'screen_slide_harness.dart';
import 'shared_header_harness.dart';

const _swipeY = 400.0;
final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);

/// Opens Ready over the Movie screen and returns where the header rests.
Future<HeaderRects> _openReady(WidgetTester tester) async {
  await openMovieScreen(tester);
  final rest = headerRects(tester);
  await tester.tap(watchButton);
  await tester.pumpAndSettle();
  return rest;
}

/// Expects the header still through a pop that has just started, Ready's
/// body sliding out midway, and the Movie screen alone after.
Future<void> _expectStillPop(WidgetTester tester, HeaderRects rest) async {
  await tester.pump();
  await expectHeaderStillFor(tester, rest, halfExit, frames: 6);
  final offset = slideOffset(tester, readyScreen);
  expect(isStrictlyBetween(offset, 0, AppMotion.slideOffset), isTrue);
  expect(slideOpacity(tester, readyScreen), lessThan(1));
  await expectHeaderStillFor(tester, rest, AppMotion.screenExit - halfExit);
  await tester.pumpAndSettle();
  expect(readyScreen, findsNothing);
  expectHeaderAtRest(tester, rest);
}

/// Drags from the start edge by [steps] moves of [step] dp, expecting the
/// header at [rest] after each.
Future<TestGesture> _dragChecking(
  WidgetTester tester,
  HeaderRects rest, {
  required int steps,
  required double step,
}) async {
  final gesture = await tester.startGesture(const Offset(5, _swipeY));
  await gesture.moveBy(const Offset(20, 0));
  await tester.pump();
  for (var index = 0; index < steps; index++) {
    await gesture.moveBy(Offset(step, 0));
    await tester.pump();
    expectHeaderAtRest(tester, rest);
  }
  expect(slideOffset(tester, readyScreen), greaterThan(0));
  return gesture;
}

void main() {
  testWidgets('AC-3: the back button pops with the header still', (
    tester,
  ) async {
    final rest = await _openReady(tester);
    await tester.tap(headerBack);
    await _expectStillPop(tester, rest);
  });

  testWidgets('AC-4: system Back pops with the header still', (tester) async {
    final rest = await _openReady(tester);
    await tester.binding.handlePopRoute();
    await _expectStillPop(tester, rest);
  });

  testWidgets('AC-5: a completed edge swipe keeps the header still', (
    tester,
  ) async {
    final rest = await _openReady(tester);
    final width = tester.getSize(readyScreen).width;

    final gesture = await _dragChecking(
      tester,
      rest,
      steps: 6,
      step: width / 10,
    );
    await gesture.up();
    await expectHeaderStillFor(tester, rest, AppMotion.screenExit);
    await tester.pumpAndSettle();

    expect(readyScreen, findsNothing);
    expectHeaderAtRest(tester, rest);
  }, variant: _ios);

  testWidgets('AC-6: a cancelled edge swipe keeps the header still and ends '
      'on Ready\'s own header', (tester) async {
    final rest = await _openReady(tester);
    final width = tester.getSize(readyScreen).width;

    final gesture = await _dragChecking(
      tester,
      rest,
      steps: 2,
      step: width / 20,
    );
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await expectHeaderStillFor(tester, rest, AppMotion.screenEnter);
    await tester.pumpAndSettle();

    expect(find.descendant(of: readyScreen, matching: headerBack), findsOne);
    expectHeaderAtRest(tester, rest);
  }, variant: _ios);
}
