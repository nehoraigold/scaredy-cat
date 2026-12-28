import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_tab.dart';
import 'package:scaredy_cat/ui/navigation/movie_search_dock.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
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

bool _ignoresTaps(WidgetTester tester, String tab) => tester
    .widget<IgnorePointer>(
      find
          .ancestor(of: screenOf(tab), matching: find.byType(IgnorePointer))
          .first,
    )
    .ignoring;

bool _tickersOn(WidgetTester tester, String tab) =>
    TickerMode.valuesOf(tester.element(screenOf(tab))).enabled;

void main() {
  testWidgets('AC-8: a hidden tab is offstage with tickers off, and only '
      'the incoming tab takes taps mid-fade', (tester) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');

    expect(_ignoresTaps(tester, 'Movies'), isTrue);
    expect(_ignoresTaps(tester, 'Settings'), isFalse);

    await tester.pumpAndSettle();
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
      final rest = contentTop(tester, 'Movies');

      await startSwitchTo(tester, 'Settings');

      expect(pillRect(tester), cellRect(tester, 'Settings'));
      expect(contentOpacity(tester, 'Settings'), 1);
      expect(contentTop(tester, 'Settings'), rest);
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
      expect(contentOpacity(tester, 'Movies'), 1);

      await tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel));
      await tester.pump();
      expect(pillRect(tester), cellRect(tester, 'Movies'));
    });
  }

  testWidgets('AC-9: turning on reduce motion mid-fade never throws', (
    tester,
  ) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfFade);

    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await tester.pump();
    await startSwitchTo(tester, 'About');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(isShown('About'), isTrue);
    expect(isShown('Settings'), isFalse);
  });

  testWidgets('AC-10: search from Settings cross-fades to Movies, and the '
      'returning bar has its pill on Movies at once', (tester) async {
    await _pumpApp(tester);
    await startSwitchTo(tester, 'Settings');
    await tester.pumpAndSettle();

    await tester.tap(searchButton);
    await tester.pump();
    await tester.pump(halfFade);
    expect(isBetween(contentOpacity(tester, 'Movies'), 0, 1), isTrue);
    expect(isBetween(contentOpacity(tester, 'Settings'), 0, 1), isTrue);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel));
    await tester.pump();
    expect(pillRect(tester), cellRect(tester, 'Movies'));
  });

  testWidgets('AC-11: semantics follow the tap in its first frame', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);

    await startSwitchTo(tester, 'About');

    expect(find.bySemanticsLabel(AboutScreen.body), findsOneWidget);
    expect(find.bySemanticsLabel(SampleMovies.haunting.title), findsNothing);
    for (final tab in tabScreens.keys) {
      final node = tester.getSemantics(
        find.ancestor(
          of: inBar(find.text(tab)),
          matching: find.byType(GlassTab),
        ),
      );
      expect(node, isSemantics(isButton: true, isSelected: tab == 'About'));
    }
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

    for (final tab in ['About', 'Settings', 'Movies']) {
      await startSwitchTo(tester, tab);
      await tester.pump(AppMotion.move);
      expect(pillRect(tester), cellRect(tester, tab));
    }
    expect(tester.takeException(), isNull);
  });
}
