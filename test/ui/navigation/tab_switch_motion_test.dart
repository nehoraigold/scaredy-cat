import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_state_harness.dart';

Future<void> _pumpApp(WidgetTester tester) =>
    AppHarness(SampleMovies.two).pump(tester);

List<double> _opacitiesAboveBar(WidgetTester tester) => [
  for (final opacity in tester.widgetList<Opacity>(
    find.ancestor(of: find.byType(GlassTabBar), matching: find.byType(Opacity)),
  ))
    opacity.opacity,
];

void main() {
  testWidgets('AC-1: the pill reaches the tapped tab after move', (
    tester,
  ) async {
    await _pumpApp(tester);

    await startSwitchTo(tester, 'Settings');
    await tester.pump(AppMotion.move);

    expect(pillRect(tester), cellRect(tester, 'Settings'));
    expect(isShown('Settings'), isTrue);
    expect(isShown('Movies'), isFalse);
    expect(await tester.pumpAndSettle(), 1, reason: 'nothing left to run');
  });

  testWidgets('AC-2: the tab is selected in the first frame, while both '
      'pages show and the pill is between tabs halfway through', (
    tester,
  ) async {
    await _pumpApp(tester);
    final movies = cellRect(tester, 'Movies');
    final settings = cellRect(tester, 'Settings');

    await startSwitchTo(tester, 'Settings');
    expect(selectedTab(tester), 1);

    await tester.pump(halfMove);
    expect([for (final tab in tabScreens.keys) isShown(tab)], [true, true]);
    expect(
      isBetween(pillRect(tester).left, movies.left, settings.left),
      isTrue,
    );
  });

  testWidgets('AC-4: the bars never move or fade while tabs switch', (
    tester,
  ) async {
    await _pumpApp(tester);
    final bar = tester.getRect(find.byType(GlassTabBar));
    final opacities = _opacitiesAboveBar(tester);

    await startSwitchTo(tester, 'Settings');
    for (final step in [Duration.zero, halfMove, halfMove]) {
      await tester.pump(step);
      expect(tester.getRect(find.byType(GlassTabBar)), bar);
      expect(_opacitiesAboveBar(tester), opacities);
    }
  });

  testWidgets('AC-5: a second tap retargets the pill from where it is', (
    tester,
  ) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfMove);
    final halfway = pillRect(tester);

    await startSwitchTo(tester, 'Movies');
    expect(pillRect(tester), halfway);
    await tester.pump(AppMotion.move);

    expect(pillRect(tester), cellRect(tester, 'Movies'));
    expect(isShown('Movies'), isTrue);
    expect(isShown('Settings'), isFalse);
    expect(await tester.pumpAndSettle(), 1, reason: 'nothing queued');
  });

  testWidgets(
    'AC-6: rapid Settings, Movies, Settings, Movies taps end on Movies',
    (tester) async {
      await _pumpApp(tester);

      for (final tab in ['Settings', 'Movies', 'Settings', 'Movies']) {
        await startSwitchTo(tester, tab);
      }
      await tester.pumpAndSettle();

      expect(selectedTab(tester), 0);
      expect(pillRect(tester), cellRect(tester, 'Movies'));
      expect([for (final tab in tabScreens.keys) isShown(tab)], [true, false]);
    },
  );

  testWidgets('AC-12: a tab tapped mid-transition is selected', (tester) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfMove);

    await startSwitchTo(tester, 'Movies');

    expect(selectedTab(tester), 0);
    await tester.pumpAndSettle();
    expect(isShown('Movies'), isTrue);
    expect(isShown('Settings'), isFalse);
  });

  testWidgets('E-2: tapping the selected tab starts no animation', (
    tester,
  ) async {
    await _pumpApp(tester);
    // #229: let the list's fade-in from loading finish first.
    await tester.pumpAndSettle();

    await startSwitchTo(tester, 'Movies');

    expect(isShown('Movies'), isTrue);
    expect(pillRect(tester), cellRect(tester, 'Movies'));
    expect(await tester.pumpAndSettle(), 1);
  });
}
