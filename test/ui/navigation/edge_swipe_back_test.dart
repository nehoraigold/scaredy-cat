import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'screen_slide_harness.dart';

const _y = 300.0;
const _slowly = Duration(seconds: 1);

double _width(WidgetTester tester) => tester.getSize(page).width;

Future<(NavigatorState, ScreenSlideRoute<void>)> _pushedOnIos(
  WidgetTester tester, {
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  final navigator = await pumpRouteHost(
    tester,
    platform: TargetPlatform.iOS,
    padding: padding,
  );
  final route = await pushPage(tester, navigator);
  await tester.pumpAndSettle();
  return (navigator, route);
}

/// Drags right from [startX] by [fraction] of the screen over [_slowly], a
/// release too slow to count as a fling.
Future<void> _slowSwipe(
  WidgetTester tester,
  double fraction, {
  double startX = 5,
}) async {
  await tester.timedDragFrom(
    Offset(startX, _y),
    Offset(_width(tester) * fraction, 0),
    _slowly,
  );
  await tester.pumpAndSettle();
}

void _expectStillOnPage(ScreenSlideRoute<void> route, WidgetTester tester) {
  expect(route.isCurrent, isTrue);
  expect(slideOpacity(tester, page), 1);
  expect(slideOffset(tester, page), 0);
}

void main() {
  testWidgets('AC-8: dragging from the start edge tracks the finger '
      'linearly', (tester) async {
    final (_, route) = await _pushedOnIos(tester);
    final gesture = await tester.startGesture(const Offset(5, _y));
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(Offset(_width(tester) / 2 - 20, 0));
    await tester.pump();

    final value = route.animation!.value;
    expect(route.popGestureInProgress, isTrue);
    expect(isStrictlyBetween(value, 0.4, 0.6), isTrue);
    expect(slideOpacity(tester, page), value);
    expect(slideOffset(tester, page), (1 - value) * AppMotion.slideOffset);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('AC-9: a slow release past halfway pops', (tester) async {
    final (navigator, _) = await _pushedOnIos(tester);
    await _slowSwipe(tester, 0.6);

    expect(page, findsNothing);
    expect(navigator.userGestureInProgress, isFalse);
  });

  testWidgets('AC-9: a fling toward the end edge pops from a short drag', (
    tester,
  ) async {
    await _pushedOnIos(tester);
    await tester.flingFrom(const Offset(5, _y), const Offset(100, 0), 1500);
    await tester.pumpAndSettle();

    expect(page, findsNothing);
  });

  testWidgets('AC-9: a slow release before halfway puts the screen back', (
    tester,
  ) async {
    final (_, route) = await _pushedOnIos(tester);
    await _slowSwipe(tester, 0.3);

    _expectStillOnPage(route, tester);
    expect(route.popGestureInProgress, isFalse);
  });

  testWidgets('AC-10: a drag starting beyond the edge strip does nothing', (
    tester,
  ) async {
    final (_, route) = await _pushedOnIos(tester);
    await _slowSwipe(tester, 0.6, startX: AppSizes.backSwipeEdge + 10);

    _expectStillOnPage(route, tester);
  });

  testWidgets('AC-10: the first route does not swipe back', (tester) async {
    final navigator = await pumpRouteHost(tester, platform: TargetPlatform.iOS);
    final route = ScreenSlideRoute<void>(
      builder: (_) => const Scaffold(key: pageKey),
    );
    navigator.pushReplacement(route);
    await tester.pumpAndSettle();
    await _slowSwipe(tester, 0.6);

    _expectStillOnPage(route, tester);
  });

  testWidgets('AC-11: a drag during the push transition is ignored', (
    tester,
  ) async {
    final navigator = await pumpRouteHost(tester, platform: TargetPlatform.iOS);
    final route = await pushPage(tester, navigator);
    await _slowSwipe(tester, 0.6);

    _expectStillOnPage(route, tester);
  });

  testWidgets('AC-11: a second finger during a swipe is ignored', (
    tester,
  ) async {
    final (_, route) = await _pushedOnIos(tester);
    final first = await tester.startGesture(const Offset(5, _y));
    await first.moveBy(const Offset(20, 0));
    await first.moveBy(const Offset(100, 0));
    await tester.pump();
    final value = route.animation!.value;

    final second = await tester.startGesture(const Offset(5, _y + 50));
    await second.moveBy(const Offset(300, 0));
    await tester.pump();
    expect(route.animation!.value, value);

    await second.up();
    await first.moveBy(const Offset(-120, 0));
    await first.up();
    await tester.pumpAndSettle();
    _expectStillOnPage(route, tester);
  });

  testWidgets('AC-12: on Android the same drag does nothing', (tester) async {
    final navigator = await pumpRouteHost(tester);
    final route = await pushPage(tester, navigator);
    await tester.pumpAndSettle();
    await _slowSwipe(tester, 0.6);

    _expectStillOnPage(route, tester);
  });

  testWidgets('AC-13: the strip reaches past a 40 dp start inset', (
    tester,
  ) async {
    await _pushedOnIos(tester, padding: const EdgeInsets.only(left: 40));
    await _slowSwipe(tester, 0.6, startX: 35);

    expect(page, findsNothing);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-14: under $name the swipe still tracks and pops', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      final (navigator, _) = await _pushedOnIos(tester);
      final gesture = await tester.startGesture(const Offset(5, _y));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveBy(Offset(_width(tester) * 0.6, 0));
      await tester.pump();
      expect(isStrictlyBetween(slideOpacity(tester, page), 0, 1), isTrue);

      await tester.pump(_slowly);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(page, findsNothing);
      expect(navigator.userGestureInProgress, isFalse);
    });
  }
}
