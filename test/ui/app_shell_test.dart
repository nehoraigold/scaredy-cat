import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../fakes/sample_movies.dart';
import 'app_harness.dart';
import 'material_app_harness.dart';

AppDestination _fake(String label, IconData icon) => AppDestination(
  label: label,
  icon: icon,
  selectedIcon: icon,
  builder: (_) => Text('$label screen'),
);

final _two = [_fake('One', Icons.looks_one), _fake('Two', Icons.looks_two)];

int _selectedIndex(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
}

void main() {
  testWidgets('AC-5: tapping About then Movies switches tabs', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'About');
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(_selectedIndex(tester), 2);

    await _tapTab(tester, 'Movies');
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(AboutScreen), findsNothing);
    expect(_selectedIndex(tester), 0);
  });

  testWidgets('AC-6: the bar shows exactly the given destinations', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, AppShell(destinations: _two));

    expect(find.byType(NavigationDestination), findsNWidgets(2));
    expect(find.byIcon(Icons.looks_one), findsOneWidget);
    expect(find.byIcon(Icons.looks_two), findsOneWidget);
    expect(find.text('One screen'), findsOneWidget);

    await _tapTab(tester, 'Two');

    expect(find.text('Two screen'), findsOneWidget);
    expect(find.text('One screen'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-7, #200 AC-7: nothing shows above the bar unless given, the '
      'bar sits above the home indicator and the body runs behind it', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: AppShell(destinations: _two)));
    final plainBar = tester.getRect(find.byType(NavigationBar));
    final screenHeight = tester.getSize(find.byType(Scaffold)).height;
    expect(plainBar.bottom, screenHeight - 34);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
    final bottomSlot = find
        .ancestor(of: find.byType(NavigationBar), matching: find.byType(Column))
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

    expect(tester.getRect(find.byType(NavigationBar)), plainBar);
    expect(tester.getBottomLeft(find.text('Above')).dy, plainBar.top);
  });

  testWidgets('AC-6: three destinations render three entries', (tester) async {
    final three = [..._two, _fake('Three', Icons.looks_3)];
    await pumpInMaterialApp(tester, AppShell(destinations: three));

    expect(find.byType(NavigationDestination), findsNWidgets(3));
    await _tapTab(tester, 'Three');

    expect(find.text('Three screen'), findsOneWidget);
    expect(_selectedIndex(tester), 2);
    expect(tester.takeException(), isNull);
  });
}
