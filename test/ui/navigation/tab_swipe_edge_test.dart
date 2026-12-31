import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'tab_motion_harness.dart';
import 'tab_swipe_harness.dart';

/// The tab whose screen shows, the bar's selected tab and the pill agree.
void _expectConsistent(WidgetTester tester) {
  final shown = shownTabs();
  expect(shown, hasLength(1));
  expectAtRestOn(tester, shown.single);
}

bool _tickersOn(WidgetTester tester, String tab) =>
    TickerMode.valuesOf(tester.element(screenOf(tab))).enabled;

void main() {
  testWidgets('E-2: with search open a sideways drag does nothing', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    await tester.tap(find.byType(MovieSearchButton));
    await tester.pumpAndSettle();

    await slowSwipe(tester, -0.6);

    expect(shownTabs(), ['Movies']);
    expect(screenLeft(tester, 'Movies'), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-2: opening search mid-drag settles back to Movies', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    final gesture = await holdSwipe(tester, -0.3);

    await tester.tap(find.byType(MovieSearchButton));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(shownTabs(), ['Movies']);
    expect(screenLeft(tester, 'Movies'), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-3: a touch during a settle grabs the page where it is', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    await (await holdSwipe(tester, -0.6)).up();
    await tester.pump(AppMotion.move ~/ 4);
    final before = screenLeft(tester, 'Settings');

    final gesture = await tester.startGesture(tester.getCenter(swipePages));
    await tester.pump(AppMotion.move);
    expect(screenLeft(tester, 'Settings'), before);
    await gesture.moveBy(Offset(pageWidth(tester) * 0.5, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    _expectConsistent(tester);
  });

  testWidgets('E-3: a touch that holds a settle and lifts as a tap lets it '
      'finish', (tester) async {
    await pumpSwipeApp(tester);
    await (await holdSwipe(tester, -0.6)).up();
    await tester.pump(AppMotion.move ~/ 4);

    await tester.tapAt(tester.getCenter(swipePages));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('E-3: two quick flings, a tap during a settle and a drag '
      'during a pill slide all end consistent', (tester) async {
    await pumpSwipeApp(tester);

    await tester.fling(swipePages, const Offset(-80, 0), 1000);
    await tester.pump(AppMotion.move ~/ 5);
    await tester.fling(swipePages, const Offset(80, 0), 1000);
    await tester.pumpAndSettle();
    _expectConsistent(tester);

    await (await holdSwipe(tester, -0.6)).up();
    await tester.pump(AppMotion.move ~/ 5);
    await tester.tap(inBar(find.text('Movies')));
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Movies');

    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfMove);
    await slowSwipe(tester, 0.6);
    expectAtRestOn(tester, 'Movies');
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-4: a cancelled drag settles back to the selected tab', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    final gesture = await holdSwipe(tester, -0.6);

    await gesture.cancel();
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('E-7: replacing the shell mid-settle disposes cleanly, and '
      'only pages on screen have tickers', (tester) async {
    await pumpSwipeApp(tester);
    expect(_tickersOn(tester, 'Settings'), isFalse);

    final gesture = await holdSwipe(tester, -0.4);
    expect(_tickersOn(tester, 'Settings'), isTrue);
    await gesture.up();
    await tester.pump(AppMotion.move ~/ 4);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(AppMotion.move);

    expect(tester.takeException(), isNull);
  });

  testWidgets('E-8: at text scale 2 the swipe and the bar still work', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpSwipeApp(tester);

    await slowSwipe(tester, -0.6);

    expectAtRestOn(tester, 'Settings');
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-9: only the selected tab is selected in semantics, mid-drag '
      'and after the settle', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSwipeApp(tester);
    bool selected(String tab) => tester
        .getSemantics(inBar(find.text(tab)))
        .getSemanticsData()
        .flagsCollection
        .isSelected
        .toBoolOrNull()!;

    final gesture = await holdSwipe(tester, -0.6);
    expect([selected('Movies'), selected('Settings')], [true, false]);
    await gesture.up();
    await tester.pumpAndSettle();

    expect([selected('Movies'), selected('Settings')], [false, true]);
    expect(find.byType(GlassTabBar), findsOneWidget);
    semantics.dispose();
  });
}
