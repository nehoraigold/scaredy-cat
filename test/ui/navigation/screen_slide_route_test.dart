import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'screen_slide_harness.dart';

/// Every opacity above [screen], from [Opacity] and [FadeTransition] alike.
Iterable<double> _opacitiesAbove(WidgetTester tester, Finder screen) => [
  for (final widget in tester.widgetList(
    find.ancestor(of: screen, matching: find.bySubtype<Widget>()),
  ))
    if (widget is Opacity)
      widget.opacity
    else if (widget is FadeTransition)
      widget.opacity.value,
];

void main() {
  testWidgets('AC-1: a pushed screen fades in while sliding slideOffset '
      'from the right, at rest after screenEnter', (tester) async {
    final navigator = await pumpRouteHost(tester);
    await pushPage(tester, navigator);

    expect(slideOpacity(tester, page), 0);
    expect(slideOffset(tester, page), AppMotion.slideOffset);

    await tester.pump(halfEnter);
    expect(isStrictlyBetween(slideOpacity(tester, page), 0, 1), isTrue);
    final offset = slideOffset(tester, page);
    expect(isStrictlyBetween(offset, 0, AppMotion.slideOffset), isTrue);

    await tester.pump(AppMotion.screenEnter - halfEnter);
    expect(slideOpacity(tester, page), 1);
    expect(slideOffset(tester, page), 0);
    expect(await tester.pumpAndSettle(), 1, reason: 'nothing left to run');
  });

  testWidgets('AC-2: the screen below never moves or fades during a push', (
    tester,
  ) async {
    final navigator = await pumpRouteHost(tester);
    final resting = tester.getRect(home);
    await pushPage(tester, navigator);

    for (var frame = 0; frame < 5; frame++) {
      expect(tester.getRect(home), resting);
      expect(_opacitiesAbove(tester, home), everyElement(1));
      await tester.pump(AppMotion.screenEnter ~/ 5);
    }
  });

  for (final (name, back) in [
    ('maybePop', (NavigatorState navigator) => navigator.maybePop()),
    ('system Back', (_) => WidgetsBinding.instance.handlePopRoute()),
  ]) {
    testWidgets('AC-3: $name fades the screen out and slides it back right '
        'over screenExit', (tester) async {
      final navigator = await pumpRouteHost(tester);
      await pushPage(tester, navigator);
      await tester.pumpAndSettle();

      await back(navigator);
      await tester.pump();
      await tester.pump(halfExit);
      expect(isStrictlyBetween(slideOpacity(tester, page), 0, 1), isTrue);
      final offset = slideOffset(tester, page);
      expect(isStrictlyBetween(offset, 0, AppMotion.slideOffset), isTrue);

      await tester.pump(AppMotion.screenExit - halfExit);
      expect(slideOpacity(tester, page), 0);
      expect(slideOffset(tester, page), AppMotion.slideOffset);
      expect(AppMotion.screenExit, lessThan(AppMotion.screenEnter));
      await tester.pumpAndSettle();
      expect(page, findsNothing);
    });
  }

  testWidgets('AC-5: in right-to-left, the screen starts toward the left', (
    tester,
  ) async {
    final navigator = await pumpRouteHost(
      tester,
      textDirection: TextDirection.rtl,
    );
    await pushPage(tester, navigator);

    expect(slideOffset(tester, page), -AppMotion.slideOffset);
  });

  testWidgets('AC-30: a reduce-motion change applies to the next pop and '
      'push', (tester) async {
    final navigator = await pumpRouteHost(tester);
    await pushPage(tester, navigator);
    await tester.pumpAndSettle();

    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await tester.pump();
    navigator.pop();
    await tester.pump();
    expect(page, findsNothing, reason: 'the pop is a cut');

    await pushPage(tester, navigator);
    expect(slideOpacity(tester, page), 1, reason: 'the push is a cut');
    expect(slideOffset(tester, page), 0);

    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    navigator.pop();
    await tester.pump();
    await tester.pump(halfExit);
    expect(isStrictlyBetween(slideOpacity(tester, page), 0, 1), isTrue);
  });

  testWidgets('AC-31: the entering screen has semantics from the first frame '
      'and takes taps midway', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    final navigator = await pumpRouteHost(tester);
    await pushPage(tester, navigator, onTap: () => taps++);

    expect(find.bySemanticsLabel(pageButtonLabel), findsOneWidget);

    await tester.pump(halfEnter);
    await tester.tap(pageButton);
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('AC-34: a popping screen takes no taps', (tester) async {
    var taps = 0;
    final navigator = await pumpRouteHost(tester);
    await pushPage(tester, navigator, onTap: () => taps++);
    await tester.pumpAndSettle();

    navigator.pop();
    await tester.pump();
    await tester.tap(pageButton, warnIfMissed: false);

    expect(taps, 0);
  });
}
