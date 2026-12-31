import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/ready_checks.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/ready_layout.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../app_harness.dart';
import 'about_screen_harness.dart';
import 'ready_screen_harness.dart';
import 'settings_screen_harness.dart';

/// One screen whose scroll view ends with [scrollEndClearance]: how to open
/// it in the app, its [screen] widget and [last] item, and which widget
/// holds its scroll end padding.
typedef ScrollEndScreen = ({
  String name,
  Future<void> Function(WidgetTester tester) open,
  Type screen,
  Finder last,
  ScrollEndPadding Function(WidgetTester tester) endPadding,
});

/// The scroll end padding a screen uses, and the context it was built in.
typedef ScrollEndPadding = ({double bottom, BuildContext context});

const _areaTitle = 'Area';

final scrollEndScreens = <ScrollEndScreen>[
  (
    name: 'Settings',
    open: (tester) async {
      await AppHarness(const []).pump(tester);
      await tapBarTab(tester, SettingsScreen.heading);
    },
    screen: SettingsScreen,
    last: find.byType(AboutMenuCard),
    endPadding: (tester) => _lastSliverPadding(tester, SettingsScreen),
  ),
  (
    name: 'About',
    open: openAbout,
    screen: AboutScreen,
    last: inAbout(find.byType(Text)).last,
    endPadding: (tester) => _paddingOf(tester, aboutContentPadding),
  ),
  (
    name: 'Movies',
    open: (tester) => AppHarness([readyMovie]).pump(tester),
    screen: MoviesScreen,
    last: find.byType(MovieRow).last,
    endPadding: (tester) => _lastSliverPadding(tester, MoviesScreen),
  ),
  (
    name: 'Settings area',
    open: (tester) async {
      await pumpSettings(tester, SettingsMenu([sampleArea(_areaTitle)]));
      await openArea(tester, _areaTitle);
    },
    screen: SettingsAreaScreen,
    last: find.text('$_areaTitle section row 1'),
    endPadding: (tester) => _scrollViewPadding(tester, SettingsAreaScreen),
  ),
  (
    name: 'Ready',
    open: openReady,
    screen: ReadyLayout,
    last: find.byType(ReadyChecks),
    endPadding: (tester) => _scrollViewPadding(tester, ReadyLayout),
  ),
];

/// The [Padding] inside About's filled box that holds its scroll end.
final aboutContentPadding = find
    .descendant(
      of: find.descendant(
        of: find.byType(AboutScreen),
        matching: find.byType(SliverFillRemaining),
      ),
      matching: find.byType(Padding),
    )
    .first;

/// The padding of the empty Movies view.
ScrollEndPadding emptyMoviesPadding(WidgetTester tester) {
  final view = find.descendant(
    of: find.byType(MoviesScreen),
    matching: find.byType(StatusView),
  );
  return _resolved(tester, view, tester.widget<StatusView>(view).padding);
}

/// Expects [padding] to be the scroll end clearance where it was built.
void expectScrollEndClearance(ScrollEndPadding padding) =>
    expect(padding.bottom, scrollEndClearance(padding.context));

ScrollEndPadding _resolved(
  WidgetTester tester,
  Finder at,
  EdgeInsetsGeometry padding,
) => (
  bottom: padding.resolve(TextDirection.ltr).bottom,
  context: tester.element(at),
);

ScrollEndPadding _paddingOf(WidgetTester tester, Finder box) =>
    _resolved(tester, box, tester.widget<Padding>(box).padding);

ScrollEndPadding _lastSliverPadding(WidgetTester tester, Type screen) {
  final sliver = find
      .descendant(of: find.byType(screen), matching: find.byType(SliverPadding))
      .last;
  return _resolved(
    tester,
    sliver,
    tester.widget<SliverPadding>(sliver).padding,
  );
}

ScrollEndPadding _scrollViewPadding(WidgetTester tester, Type screen) {
  final view = find.descendant(
    of: find.byType(screen),
    matching: find.byType(SingleChildScrollView),
  );
  return _resolved(
    tester,
    view,
    tester.widget<SingleChildScrollView>(view).padding!,
  );
}
