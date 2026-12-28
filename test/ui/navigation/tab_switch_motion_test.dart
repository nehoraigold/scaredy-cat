import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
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
  testWidgets('AC-1: pill and content reach their end state after move', (
    tester,
  ) async {
    await _pumpApp(tester);

    await startSwitchTo(tester, 'Settings');
    await tester.pump(AppMotion.move);

    expect(pillRect(tester), cellRect(tester, 'Settings'));
    expect(contentOpacity(tester, 'Settings'), 1);
    expect(isShown('Movies'), isFalse);
    expect(await tester.pumpAndSettle(), 1, reason: 'nothing left to run');
  });

  testWidgets('AC-2: halfway through, both tabs and the pill are between', (
    tester,
  ) async {
    await _pumpApp(tester);
    final movies = cellRect(tester, 'Movies');
    final settings = cellRect(tester, 'Settings');

    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfFade);

    expect(isBetween(contentOpacity(tester, 'Settings'), 0, 1), isTrue);
    expect(isBetween(contentOpacity(tester, 'Movies'), 0, 1), isTrue);
    expect(
      isBetween(pillRect(tester).left, movies.left, settings.left),
      isTrue,
    );
  });

  testWidgets('AC-3: the incoming tab rises 8 dp; the outgoing one only '
      'fades', (tester) async {
    await _pumpApp(tester);
    final rest = contentTop(tester, 'Movies');

    await startSwitchTo(tester, 'Settings');
    expect(contentTop(tester, 'Settings'), moreOrLessEquals(rest + 8));
    expect(contentTop(tester, 'Movies'), rest);

    await tester.pump(halfFade);
    expect(contentTop(tester, 'Movies'), rest);
    await tester.pump(halfFade);
    expect(contentTop(tester, 'Settings'), rest);
  });

  testWidgets('AC-4: the bars never move or fade while tabs switch', (
    tester,
  ) async {
    await _pumpApp(tester);
    final bar = tester.getRect(find.byType(GlassTabBar));
    final opacities = _opacitiesAboveBar(tester);

    await startSwitchTo(tester, 'Settings');
    for (final step in [Duration.zero, halfFade, halfFade]) {
      await tester.pump(step);
      expect(tester.getRect(find.byType(GlassTabBar)), bar);
      expect(_opacitiesAboveBar(tester), opacities);
    }
  });

  testWidgets('AC-5: a second tap retargets from the current value', (
    tester,
  ) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfFade);
    final halfway = contentOpacity(tester, 'Settings');

    await startSwitchTo(tester, 'About');
    // Close, not equal: the leave curve differs slightly from the enter one.
    expect(
      contentOpacity(tester, 'Settings'),
      moreOrLessEquals(halfway, epsilon: 0.05),
    );
    await tester.pump(AppMotion.move);

    expect(pillRect(tester), cellRect(tester, 'About'));
    expect(contentOpacity(tester, 'About'), 1);
    expect(isShown('Settings'), isFalse);
    expect(await tester.pumpAndSettle(), 1, reason: 'nothing queued');
  });

  testWidgets('AC-6: rapid Settings, About, Movies taps end on Movies', (
    tester,
  ) async {
    await _pumpApp(tester);

    for (final tab in ['Settings', 'About', 'Movies']) {
      await startSwitchTo(tester, tab);
    }
    await tester.pumpAndSettle();

    expect(selectedTab(tester), 0);
    expect(pillRect(tester), cellRect(tester, 'Movies'));
    expect(
      [for (final tab in tabScreens.keys) isShown(tab)],
      [true, false, false],
    );
  });

  testWidgets('AC-12: a tab tapped mid-transition is selected', (tester) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'About');
    await tester.pump(halfFade);

    await startSwitchTo(tester, 'Settings');

    expect(selectedTab(tester), 1);
    await tester.pumpAndSettle();
    expect(isShown('Settings'), isTrue);
    expect(isShown('About'), isFalse);
  });

  testWidgets('E-2: tapping the selected tab starts no animation', (
    tester,
  ) async {
    await _pumpApp(tester);

    await startSwitchTo(tester, 'Movies');

    expect(contentOpacity(tester, 'Movies'), 1);
    expect(await tester.pumpAndSettle(), 1);
  });
}
