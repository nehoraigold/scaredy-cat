import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../screens/movies_screen_harness.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

const _otherTab = {'Movies': 'Settings', 'Settings': 'Movies'};

bool _tickersOn(WidgetTester tester, String tab) =>
    TickerMode.valuesOf(tester.element(screenOf(tab))).enabled;

/// Whether each tab, in bar order, is selected for screen readers.
List<bool> _selectedInSemantics(WidgetTester tester) => [
  for (final tab in tabScreens.keys)
    tester
        .getSemantics(inBar(find.text(tab)))
        .getSemanticsData()
        .flagsCollection
        .isSelected
        .toBoolOrNull()!,
];

/// The tab's label looks fully selected.
void _expectSelectedLabel(WidgetTester tester, String tab) {
  final label = tester.widget<Text>(inBar(find.text(tab))).style!;
  expect(label.color, AppLook.standard.glass.tabSelected);
  expect(label.fontWeight, AppGlassTypography.tabLabelSelected.fontWeight);
}

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-8: with $name a tab tap cuts in its first frame', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await pumpSwipeApp(tester);

      for (final tab in _otherTab.values) {
        await startSwitchTo(tester, tab);
        expectAtRestOn(tester, tab);
        _expectSelectedLabel(tester, tab);
        expect(await tester.pumpAndSettle(), 1, reason: 'no frames left');
      }
    });
  }

  final searchFrom = <String, Future<void> Function(WidgetTester)>{
    'at rest on Settings': (tester) => tapTab(tester, 'Settings'),
    'mid-slide to Settings': (tester) => slideFor(tester, 'Settings', ms(60)),
  };
  searchFrom.forEach((name, reachState) {
    testWidgets('AC-10, #546 AC-5: search $name slides to Movies as a tap on '
        'its tab does', (tester) async {
      await pumpSwipeApp(tester);
      await reachState(tester);
      final start = pagePosition(tester);

      await tester.tap(searchButton);
      await tester.pump();
      expect(find.byType(MovieSearchField), findsOneWidget);
      expect(selectedTab(tester), 0);
      for (var time = Duration.zero; time < AppMotion.move; time += ms(16)) {
        final expected = slidePosition(time, from: start, to: 0);
        expect(pagePosition(tester), atPosition(expected), reason: '$time');
        await tester.pump(ms(16));
      }

      await tester.pumpAndSettle();
      await closeSearch(tester);
      expectAtRestOn(tester, 'Movies');
    });
  });

  testWidgets('AC-10, #546 AC-5: search mid-slide to Movies leaves the slide '
      'as it was', (tester) async {
    await pumpSwipeApp(tester);
    await tapTab(tester, 'Settings');
    await slideFor(tester, 'Movies', ms(60));

    await tester.tap(searchButton);
    await tester.pump();
    for (var time = ms(60); time < AppMotion.move; time += ms(16)) {
      final expected = slidePosition(time, from: 1, to: 0);
      expect(pagePosition(tester), atPosition(expected), reason: '$time');
      await tester.pump(ms(16));
    }

    await tester.pumpAndSettle();
    await closeSearch(tester);
    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-11: a tap selects the tab for screen readers at once, and '
      'the old page goes offstage when the slide ends', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSwipeApp(tester);

    await startSwitchTo(tester, 'Settings');
    expect(_selectedInSemantics(tester), [false, true]);

    await tester.pump(ms(60));
    expect(_tickersOn(tester, 'Movies'), isTrue);
    expect(_tickersOn(tester, 'Settings'), isTrue);

    await tester.pump(AppMotion.move);
    expectAtRestOn(tester, 'Settings');
    expect(_tickersOn(tester, 'Movies'), isFalse);
    semantics.dispose();
  });

  testWidgets('AC-12: mid-slide the bars, search button, background and fade '
      'stay in place', (tester) async {
    await playThenLeave(tester);
    final fixed = [
      nowPlayingBar,
      find.byType(GlassTabBar),
      searchButton,
      find.byType(ScreenBackground),
      find.byType(BottomFade),
    ];
    List<Rect> rects() => [for (final part in fixed) tester.getRect(part)];
    final before = rects();

    await slideFor(tester, 'Settings', ms(60));

    expect(shownTabs(), ['Movies', 'Settings']);
    expect(rects(), before);
  });
}
