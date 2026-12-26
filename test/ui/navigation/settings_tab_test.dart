import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/app_destinations.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';

Finder _inBar(Finder finder) =>
    find.descendant(of: find.byType(NavigationBar), matching: finder);

final _screenHeading = find.descendant(
  of: find.byType(SettingsScreen),
  matching: find.text(SettingsScreen.heading),
);

AppDestination get _settings =>
    appDestinations.singleWhere((tab) => tab.label == 'Settings');

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(_inBar(find.text(label)));
  await tester.pumpAndSettle();
}

/// A shell whose Settings tab has enough test sections to scroll.
Future<void> _pumpScrollingSettings(WidgetTester tester) async {
  final status = SettingsSaveStatus();
  addTearDown(status.dispose);
  final sections = [
    for (var i = 1; i <= 6; i++) sampleSection('Section $i', rowCount: 3),
  ];
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: status,
      child: MaterialApp(
        home: AppShell(
          destinations: [
            AppDestination(
              label: 'Settings',
              icon: _settings.icon,
              selectedIcon: _settings.selectedIcon,
              builder: (_) => SettingsScreen(sections: sections),
            ),
            AppDestination(
              label: 'About',
              icon: Icons.info_outline,
              selectedIcon: Icons.info,
              builder: (_) => const AboutScreen(),
            ),
          ],
        ),
      ),
    ),
  );
}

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
  testWidgets('AC-1: the bar shows Movies, Settings, About in order', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(appDestinations.map((tab) => tab.label), [
      'Movies',
      'Settings',
      'About',
    ]);
    final labels = ['Movies', 'Settings', 'About'];
    final lefts = [
      for (final label in labels)
        tester.getTopLeft(_inBar(find.text(label))).dx,
    ];
    expect(lefts, orderedEquals([...lefts]..sort()));
    expect(_inBar(find.byIcon(Icons.settings_outlined)), findsOneWidget);
    expect(_inBar(find.byIcon(Icons.settings)), findsNothing);
  });

  testWidgets('AC-1 and E-6: selected, Settings shows the filled icon', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'Settings');

    expect(_inBar(find.byIcon(Icons.settings)), findsOneWidget);
    expect(_inBar(find.byIcon(Icons.settings_outlined)), findsNothing);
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

    await _tapTab(tester, 'About');
    await _tapTab(tester, 'Settings');

    expect(_settingsScrollOffset(tester), scrolled);
  });
}
