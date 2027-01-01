import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/navigation/routes/settings_area_route.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../../fakes/sample_movies.dart';
import '../navigation/tab_state_harness.dart';
import '../watch_movie.dart';
import 'settings_mockup_menu.dart';
import 'settings_screen_harness.dart';

Finder _inArea(Finder finder) =>
    find.descendant(of: find.byType(SettingsAreaScreen), matching: finder);

Finder get _back => find.descendant(
  of: find.byType(ScreenHeader),
  matching: find.byType(GlassIconButton),
);

void main() {
  testWidgets('AC-5: a row opens its area under a header with its title, the '
      'now-playing slot, and no tab bar or search dock', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);

    await openArea(tester, 'Warnings');

    final header = tester.widget<ScreenHeader>(
      _inArea(find.byType(ScreenHeader)),
    );
    expect(header.title, 'Warnings');
    expect(_inArea(find.byType(NowPlayingSlot)), findsOneWidget);
    expect(find.byType(GlassTabBar).hitTestable(), findsNothing);
    expect(find.byType(MovieSearchDock).hitTestable(), findsNothing);
    expect(
      ModalRoute.of(tester.element(find.byType(SettingsAreaScreen))),
      isA<SettingsAreaRoute>(),
    );
  });

  testWidgets('AC-5: the header\'s Back and system Back return to Settings', (
    tester,
  ) async {
    final app = await pumpSettings(tester, mockupSettingsMenu);

    await openArea(tester, 'Warnings');
    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsAreaScreen), findsNothing);
    // The menu's three areas, then How it works and About.
    expect(find.byType(SettingsAreaRow).hitTestable(), findsNWidgets(5));

    await openArea(tester, 'Spoilers');
    await app.systemBack(tester);
    expect(find.byType(SettingsAreaScreen), findsNothing);
    expect(selectedTab(tester), 1);
  });

  testWidgets('E-3: the iOS edge swipe pops to Settings and keeps the tab', (
    tester,
  ) async {
    await pumpSettings(tester, mockupSettingsMenu);
    await openArea(tester, 'Warnings');

    final width = tester.getSize(find.byType(SettingsAreaScreen)).width;
    await tester.timedDragFrom(
      const Offset(5, 300),
      Offset(width * 0.6, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsAreaScreen), findsNothing);
    expect(selectedTab(tester), 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('AC-6: while a movie plays, the bar shows at the bottom with no '
      'gap below it', (tester) async {
    final app = await pumpSettings(
      tester,
      mockupSettingsMenu,
      movies: SampleMovies.two,
    );
    await tapBarTab(tester, 'Movies');
    await app.openMovie(tester, SampleMovies.two.first.title);
    await watchMovie(tester);
    await app.systemBack(tester);
    await tapBarTab(tester, 'Settings');

    await openArea(tester, 'Warnings');

    expect(_inArea(find.byType(NowPlayingBar)), findsOneWidget);
    final slot = tester.widget<NowPlayingSlot>(
      _inArea(find.byType(NowPlayingSlot)),
    );
    expect(slot.gapBelow, NowPlayingBar.noGap);
  });

  testWidgets('AC-6: with nothing playing, no bar shows', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);

    await openArea(tester, 'Warnings');

    expect(find.byType(NowPlayingBar), findsNothing);
  });

  testWidgets('AC-7: a titled and an untitled section show in order, only '
      'the titled one with a heading', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);

    await openArea(tester, mockupDisplayTitle);

    final views = tester
        .widgetList<SettingsSectionView>(find.byType(SettingsSectionView))
        .toList();
    expect(views.map((view) => view.title), [null, 'During the movie']);
    expect(find.byType(SectionHeading), findsOneWidget);
    final reduceMotion = tester.getTopLeft(find.text(mockupReduceMotionTitle));
    final keepOn = tester.getTopLeft(find.text('Keep screen on'));
    expect(reduceMotion.dy, lessThan(keepOn.dy));
  });

  testWidgets('E-2: open does nothing from a route that is not on top', (
    tester,
  ) async {
    await pumpSettings(tester, mockupSettingsMenu);
    final menu = tester.element(find.byType(SettingsAreaRow).first);
    await openArea(tester, 'Warnings');

    SettingsAreaRoute.open(menu, mockupSettingsMenu.areas.last);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsAreaScreen), findsOneWidget);
    expect(find.text(mockupDisplayTitle), findsNothing);
  });

  testWidgets('E-4: a title that wraps at 2x text shows without overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const longTitle = 'A very long area title that wraps';
    await pumpSettings(tester, SettingsMenu([sampleArea(longTitle)]));

    await openArea(tester, longTitle);

    expect(tester.takeException(), isNull);
    final title = _inArea(find.text(longTitle));
    expect(tester.getSize(title).height, greaterThan(34 * 2 * 1.5));
  });

  testWidgets('E-6: one section of one row fits without scrolling, and many '
      'rows scroll', (tester) async {
    await pumpSettings(
      tester,
      SettingsMenu([
        sampleArea('One'),
        sampleArea('Many', sections: [sampleSection('Long', rowCount: 12)]),
      ]),
    );

    await openArea(tester, 'One');
    expect(_scrollExtent(tester), 0);
    await tester.tap(_back);
    await tester.pumpAndSettle();

    await openArea(tester, 'Many');
    expect(_scrollExtent(tester), greaterThan(0));
  });
}

double _scrollExtent(WidgetTester tester) => tester
    .state<ScrollableState>(_inArea(find.byType(Scrollable)))
    .position
    .maxScrollExtent;
