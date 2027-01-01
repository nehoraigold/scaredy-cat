import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_fade.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_dock_row.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../find_glyph.dart';
import '../pump_each_frame.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_slide_harness.dart';

final tabBar = find.byType(GlassTabBar);
final searchField = find.byType(MovieSearchField);
final magnifyingGlass = findGlyph(AppGlyph.search);
final _closeGlyph = findGlyph(AppGlyph.close);
final _hint = find.text(MovieSearchField.hint);

/// Makes the test view a 360×640 phone at pixel ratio 1.
void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Taps where the round button is, whether it opens or closes search, and
/// pumps the one frame that starts the change.
Future<void> tapSearchButton(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(searchButton));
  await tester.pump();
}

/// Each way to close search, pumping the one frame that starts it.
final searchClosers = <String, Future<void> Function(WidgetTester)>{
  'Close': tapSearchButton,
  'system Back': (tester) async {
    await tester.binding.handlePopRoute();
    await tester.pump();
  },
};

/// The app at rest on Movies, by what its bottom bar shows.
final closedBars = <String, Future<void> Function(WidgetTester)>{
  'the tab bar alone': (tester) => AppHarness(SampleMovies.two).pump(tester),
  'a now-playing bar': playThenLeave,
};

/// How open search looks, from 0 to 1, read from where the magnifying glass
/// is between the button and its place in the field.
double searchProgress(WidgetTester tester) {
  final row = tester.getRect(find.byType(SearchDockRow));
  final closed = tester.getCenter(searchButton).dx;
  final open =
      row.left +
      MovieSearchField.glyphInsetIn(AppLook.standard) +
      AppSizes.dockIcon / 2;
  return (tester.getCenter(magnifyingGlass).dx - closed) / (open - closed);
}

/// Checks every frame of a move [from] one progress [to] another that just
/// started, running [check] in each, and that nothing moves after it.
Future<void> expectSearchMoves(
  WidgetTester tester, {
  required double from,
  required double to,
  VoidCallback? check,
}) async {
  for (var time = Duration.zero; time < AppMotion.move; time += oneFrame) {
    final expected = slidePosition(time, from: from, to: to);
    expect(searchProgress(tester), atPosition(expected), reason: '$time');
    check?.call();
    await tester.pump(oneFrame);
  }
  expect(searchProgress(tester), atPosition(to), reason: 'settled');
  check?.call();
  expect(tester.hasRunningAnimations, isFalse, reason: 'nothing queued');
}

/// Where each part of the bottom bar is and how visible it is, by name.
/// Parts that aren't there are left out.
Map<String, Object> barLook(WidgetTester tester) => {
  for (final (name, part) in [
    ('button', searchButton),
    ('magnifying glass', magnifyingGlass),
    ('tab bar', tabBar),
    ('field', searchField),
    ('now playing', nowPlayingBar),
    for (final tab in allTabs) ('$tab tab', find.widgetWithText(GlassTab, tab)),
  ])
    if (part.evaluate().isNotEmpty) '$name rect': tester.getRect(part),
  for (final (name, part) in [
    ('tab bar', tabBar),
    ('field', searchField),
    ('now playing', nowPlayingBar),
  ])
    if (part.evaluate().isNotEmpty)
      '$name opacity': GlassFade.of(tester.element(part)),
  'close glyph opacity': tester.widget<GlyphIcon>(_closeGlyph).color.a,
  if (searchField.evaluate().isNotEmpty)
    'text opacity': tester.widget<MovieSearchField>(searchField).textOpacity,
};

/// Runs [act], which takes one frame, and checks that no part that was there
/// before and after it moved or changed its opacity.
Future<void> expectNoJump(
  WidgetTester tester,
  Future<void> Function() act,
) async {
  final before = barLook(tester);
  await act();
  final after = barLook(tester);
  expect(
    {for (final key in after.keys.where(before.containsKey)) key: after[key]},
    {for (final key in before.keys.where(after.containsKey)) key: before[key]},
  );
}

/// A check for every frame of a transition that starts or ends at [closed],
/// the [barLook] while search was closed: the parts keep their distances, and
/// what doesn't move stays where it was.
VoidCallback barHoldsTogether(
  WidgetTester tester,
  Map<String, Object> closed,
) => () {
  final now = barLook(tester);
  for (final part in ['button', 'now playing', 'Movies tab', 'Settings tab']) {
    expect(now['$part rect'], anyOf(isNull, closed['$part rect']));
  }
  final icon = tester.widget<GlyphIcon>(magnifyingGlass);
  expect(icon.color.a, 1, reason: 'magnifying glass');
  final field = now['field rect'] as Rect?;
  if (field != null) _expectFieldInPlace(tester, field, now);
};

void _expectFieldInPlace(
  WidgetTester tester,
  Rect field,
  Map<String, Object> now,
) {
  final button = now['button rect']! as Rect;
  final glass = now['magnifying glass rect']! as Rect;
  final tabs = now['tab bar rect'] as Rect?;
  expect(field.right, closeTo(button.left - AppSpacing.dockGap, 1e-6));
  expect(tabs?.right ?? 0, lessThanOrEqualTo(field.left + 1e-6));
  expect([field.top, field.bottom], [button.top, button.bottom]);
  // Before the field has any width, its text is nowhere to be seen.
  if (field.width == 0 || _hint.evaluate().isEmpty) return;
  expect(
    tester.getTopLeft(_hint).dx,
    closeTo(glass.right + AppSpacing.searchFieldGap, 1e-6),
  );
}
