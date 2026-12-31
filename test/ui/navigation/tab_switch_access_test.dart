import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_motion_harness.dart';

Future<void> _pumpApp(WidgetTester tester) =>
    AppHarness(SampleMovies.two).pump(tester);

TextStyle _labelStyle(WidgetTester tester, String label) =>
    tester.widget<Text>(inBar(find.text(label))).style!;

bool _tickersOn(WidgetTester tester, String tab) =>
    TickerMode.valuesOf(tester.element(screenOf(tab))).enabled;

void main() {
  testWidgets('AC-8: a hidden tab is offstage with tickers off once the '
      'slide ends', (tester) async {
    await _pumpApp(tester);

    await startSwitchTo(tester, 'Settings');
    expect(isShown('Settings'), isFalse);
    expect(_tickersOn(tester, 'Settings'), isFalse);
    await tester.pump(AppMotion.move);

    expect(isShown('Movies'), isFalse);
    expect(_tickersOn(tester, 'Movies'), isFalse);
    expect(_tickersOn(tester, 'Settings'), isTrue);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-9: with $name the switch, pill and label are a cut', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _pumpApp(tester);

      await startSwitchTo(tester, 'Settings');

      expect(pillRect(tester), cellRect(tester, 'Settings'));
      expect(isShown('Settings'), isTrue);
      expect(isShown('Movies'), isFalse);
      final label = _labelStyle(tester, 'Settings');
      expect(label.color, AppGlassColors.tabSelected);
      expect(label.fontWeight, AppGlassTypography.tabLabelSelected.fontWeight);
      expect(await tester.pumpAndSettle(), 1, reason: 'no frames left');
    });

    testWidgets('AC-10: with $name search opens and closes with no '
        'animation', (tester) async {
      useReduceMotionSetting(tester, setting);
      await _pumpApp(tester);
      await startSwitchTo(tester, 'Settings');

      await tester.tap(searchButton);
      await tester.pump();
      expect(shownTab(tester), 0);
      expect(isShown('Settings'), isFalse);
      expect(isShown('Movies'), isTrue);

      await tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel));
      await tester.pump();
      expect(pillRect(tester), cellRect(tester, 'Movies'));
    });
  }

  testWidgets('AC-9: turning on reduce motion mid-slide never throws', (
    tester,
  ) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfMove);

    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await tester.pump();
    await startSwitchTo(tester, 'Movies');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(isShown('Movies'), isTrue);
    expect(isShown('Settings'), isFalse);
  });

  testWidgets('AC-10: search from Settings shows Movies at once, and the '
      'returning bar has its pill on Movies at once', (tester) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pumpAndSettle();

    await tester.tap(searchButton);
    await tester.pump();
    expect(isShown('Movies'), isTrue);
    expect(isShown('Settings'), isFalse);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel));
    await tester.pump();
    expect(pillRect(tester), cellRect(tester, 'Movies'));
  });

  testWidgets('AC-11: the tab is selected for screen readers in the first '
      'frame of a tap, and the page follows when the slide ends', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);

    await startSwitchTo(tester, 'Settings');

    for (final tab in tabScreens.keys) {
      final node = tester.getSemantics(
        find.ancestor(
          of: inBar(find.text(tab)),
          matching: find.byType(GlassTab),
        ),
      );
      expect(node, isSemantics(isButton: true, isSelected: tab == 'Settings'));
    }

    await tester.pump(AppMotion.move);
    expect(
      find.bySemanticsLabel(RegExp('^${AboutMenuCard.title}')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(SampleMovies.haunting.title), findsNothing);
    semantics.dispose();
  });

  testWidgets('E-7: at text scale 2 on a 320 dp screen the pill covers one '
      'cell and nothing overflows', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester);

    for (final tab in ['Settings', 'Movies']) {
      await startSwitchTo(tester, tab);
      await tester.pump(AppMotion.move);
      expect(pillRect(tester), cellRect(tester, tab));
    }
    expect(tester.takeException(), isNull);
  });
}
