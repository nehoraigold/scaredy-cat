import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glass_tab.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../fakes/sample_movies.dart';
import 'app_harness.dart';
import 'find_glyph.dart';
import 'material_app_harness.dart';

AppDestination _fake(String label, AppGlyph glyph) => AppDestination(
  label: label,
  glyph: glyph,
  builder: (_) => Text('$label screen'),
);

final _two = [_fake('One', AppGlyph.movies), _fake('Two', AppGlyph.settings)];

int _selectedIndex(WidgetTester tester) =>
    tester.widget<GlassTabBar>(find.byType(GlassTabBar)).selectedIndex;

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
}

void main() {
  testWidgets('AC-5: tapping Settings then Movies switches tabs', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'Settings');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(_selectedIndex(tester), 1);

    await _tapTab(tester, 'Movies');
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(_selectedIndex(tester), 0);
  });

  testWidgets('AC-6: the bar shows exactly the given destinations', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, AppShell(destinations: _two));

    expect(find.byType(GlassTab), findsNWidgets(2));
    expect(findGlyph(AppGlyph.movies), findsOneWidget);
    expect(findGlyph(AppGlyph.settings), findsOneWidget);
    expect(find.text('One screen'), findsOneWidget);

    await _tapTab(tester, 'Two');

    expect(find.text('Two screen'), findsOneWidget);
    expect(find.text('One screen'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-7: nothing shows above the bar unless given, and the body '
      'runs behind it', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: AppShell(destinations: _two)));
    final plainBar = tester.getRect(find.byType(GlassTabBar));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
    final bottomSlot = find
        .ancestor(of: find.byType(GlassTabBar), matching: find.byType(Column))
        .first;
    expect(tester.getSize(bottomSlot).height, plainBar.height);

    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          destinations: _two,
          aboveNavigationBar: const SizedBox(height: 10, child: Text('Above')),
        ),
      ),
    );

    expect(tester.getRect(find.byType(GlassTabBar)), plainBar);
    expect(tester.getBottomLeft(find.text('Above')).dy, plainBar.top);
  });

  testWidgets('AC-6: three destinations render three entries', (tester) async {
    final three = [..._two, _fake('Three', AppGlyph.about)];
    await pumpInMaterialApp(tester, AppShell(destinations: three));

    expect(find.byType(GlassTab), findsNWidgets(3));
    await _tapTab(tester, 'Three');

    expect(find.text('Three screen'), findsOneWidget);
    expect(_selectedIndex(tester), 2);
    expect(tester.takeException(), isNull);
  });
}
