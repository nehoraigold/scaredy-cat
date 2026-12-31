import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../watch_movie.dart';
import 'bottom_fade_harness.dart';
import 'settings_screen_harness.dart';

export 'bottom_fade_harness.dart' show usePhone;

/// Enough sections that the area scrolls on any phone.
final longArea = sampleArea(
  'Long Area',
  sections: [
    for (var i = 1; i <= 6; i++) sampleSection('Section $i', rowCount: 2),
  ],
);

/// Opens [area] (by default [longArea]) from Settings. With [barShowing],
/// [nowPlayingMovie] plays first, so the now-playing bar shows at the bottom.
Future<AppHarness> openLongArea(
  WidgetTester tester, {
  bool barShowing = false,
  SettingsArea? area,
}) async {
  final shown = area ?? longArea;
  final app = AppHarness([nowPlayingMovie])
    ..settingsMenu = SettingsMenu([shown]);
  await app.pump(tester);
  if (barShowing) {
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);
  }
  await tapBarTab(tester, SettingsScreen.heading);
  await openArea(tester, shown.title);
  return app;
}

final _areaScreen = find.byType(SettingsAreaScreen);

final areaScrollable = find
    .descendant(of: _areaScreen, matching: find.byType(Scrollable))
    .first;

ScrollPosition areaPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(areaScrollable).position;

/// Drags the area well past its end and lets it settle. The drag starts
/// near the top, because at large text the bar can cover the middle.
Future<void> scrollAreaToEnd(WidgetTester tester) async {
  final top = tester.getRect(areaScrollable).topCenter;
  await tester.dragFrom(top + const Offset(0, 120), const Offset(0, -5000));
  await tester.pumpAndSettle();
}

Rect areaFadeRect(WidgetTester tester) => fadeRectIn(tester, _areaScreen);

double areaBarArea(WidgetTester tester) => barAreaIn(tester, _areaScreen);

/// The fade height the rule gives for the current scroll offset: the bar
/// area grown by the content below, up to full height.
double expectedAreaFade(WidgetTester tester) {
  final barArea = areaBarArea(tester);
  final grown = barArea + areaPosition(tester).extentAfter;
  return math.max(barArea, math.min(grown, AppSizes.bottomFadeHeight));
}

Rect lastCardRect(WidgetTester tester) => tester.getRect(
  find
      .descendant(of: _areaScreen, matching: find.byType(SettingsSectionView))
      .last,
);

void expectLastCardClearOfFade(WidgetTester tester) {
  expect(
    lastCardRect(tester).bottom,
    lessThanOrEqualTo(areaFadeRect(tester).top),
  );
}
