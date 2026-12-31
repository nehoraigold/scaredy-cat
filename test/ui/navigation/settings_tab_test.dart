import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../find_glyph.dart';
import '../screens/settings_screen_harness.dart';

Finder _inBar(Finder finder) =>
    find.descendant(of: find.byType(GlassTabBar), matching: finder);

final _screenHeading = find.descendant(
  of: find.byType(SettingsScreen),
  matching: find.text(SettingsScreen.heading),
);

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(_inBar(find.text(label)));
  await tester.pumpAndSettle();
}

/// The app with a Settings menu of enough test areas to scroll, on Settings.
Future<void> _pumpScrollingSettings(WidgetTester tester) => pumpSettings(
  tester,
  SettingsMenu([for (var i = 1; i <= 12; i++) sampleArea('Area $i')]),
);

double _settingsScrollOffset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scrollable),
      ),
    )
    .position
    .pixels;

void main() {
  testWidgets('AC-1, #248 AC-7: the bar shows only Movies, then Settings', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    final labels = ['Movies', 'Settings'];
    expect(appDestinations.map((tab) => tab.label), labels);
    expect(_inBar(find.text('About')), findsNothing);
    final lefts = [
      for (final label in labels)
        tester.getTopLeft(_inBar(find.text(label))).dx,
    ];
    expect(lefts, orderedEquals([...lefts]..sort()));
    expect(_inBar(findGlyph(AppGlyph.settings)), findsOneWidget);
  });

  testWidgets('AC-1 and E-6: selected, Settings keeps its sliders glyph '
      'and is reported selected', (tester) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'Settings');

    expect(_inBar(findGlyph(AppGlyph.settings)), findsOneWidget);
    final node = tester.getSemantics(_inBar(find.text('Settings')));
    expect(node, isSemantics(isSelected: true));
    expect(node.label, contains('Settings'));
    semantics.dispose();
  });

  testWidgets('AC-2: Settings shows its header, and Movies comes back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'Settings');
    final heading = _screenHeading.hitTestable();
    expect(heading, findsOneWidget);
    expect(tester.getSemantics(heading), isSemantics(isHeader: true));

    await _tapTab(tester, 'Movies');
    expect(find.byType(MoviesScreen).hitTestable(), findsOneWidget);
    expect(_screenHeading.hitTestable(), findsNothing);
    semantics.dispose();
  });

  testWidgets('AC-16: the Settings scroll offset survives a tab switch', (
    tester,
  ) async {
    await _pumpScrollingSettings(tester);
    await tester.drag(find.byType(SettingsScreen), const Offset(0, -300));
    await tester.pumpAndSettle();
    final scrolled = _settingsScrollOffset(tester);
    expect(scrolled, greaterThan(0));

    await _tapTab(tester, 'Movies');
    await _tapTab(tester, 'Settings');

    expect(_settingsScrollOffset(tester), scrolled);
  });
}
