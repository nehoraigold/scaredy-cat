import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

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

/// Taps [label], checks its tab [index] is selected in the first frame, and
/// waits out the slide.
Future<void> _tapTab(WidgetTester tester, String label, int index) async {
  await tester.tap(find.text(label));
  await tester.pump();
  expect(_selectedIndex(tester), index);
  await tester.pump(AppMotion.move);
}

void main() {
  testWidgets('AC-5: tapping Settings then Movies switches tabs', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'Settings', 1);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(_selectedIndex(tester), 1);

    await _tapTab(tester, 'Movies', 0);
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

    await _tapTab(tester, 'Two', 1);

    expect(find.text('Two screen'), findsOneWidget);
    expect(find.text('One screen'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-7: the bottom bar is the tab bar alone unless given, and the '
      'body runs behind it', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: AppShell(destinations: _two)));
    final plainBar = tester.getRect(find.byType(GlassTabBar));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
    expect(
      tester.getTopLeft(find.byType(FloatingBottomBar)).dy,
      plainBar.top,
      reason: 'nothing above the tab bar',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          destinations: _two,
          bottomBar: (_, tabBar) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10, child: Text('Above')),
              tabBar(),
            ],
          ),
        ),
      ),
    );

    expect(tester.getRect(find.byType(GlassTabBar)).top, plainBar.top);
    expect(tester.getBottomLeft(find.text('Above')).dy, plainBar.top);
  });

  testWidgets('AC-6, #424 E-14: three destinations render three entries, and '
      'a tap slides from the first to the third', (tester) async {
    final three = [..._two, _fake('Three', AppGlyph.about)];
    await pumpInMaterialApp(tester, AppShell(destinations: three));

    expect(find.byType(GlassTab), findsNWidgets(3));
    await _tapTab(tester, 'Three', 2);

    expect(find.text('Three screen'), findsOneWidget);
    expect(find.text('One screen'), findsNothing);
    expect(find.text('Two screen'), findsNothing);
    expect(await tester.pumpAndSettle(), 1, reason: 'at rest after move');
    expect(_selectedIndex(tester), 2);
    expect(tester.takeException(), isNull);
  });
}
