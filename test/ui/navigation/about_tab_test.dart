import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';

final _aboutTab = find.descendant(
  of: find.byType(GlassTabBar),
  matching: find.text('About'),
);
final _moviesTab = find.descendant(
  of: find.byType(GlassTabBar),
  matching: find.text('Movies'),
);

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-12: About opens as a tab with no back button', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapAndSettle(tester, _aboutTab);
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await _tapAndSettle(tester, _moviesTab);
    expect(find.byType(AboutScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('E-1: with About open, "About" is the heading and the tab', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapAndSettle(tester, _aboutTab);

    expect(find.text('About'), findsNWidgets(2));
  });

  testWidgets('E-3: ten rapid tab alternations end on the last tap', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    for (var i = 0; i < 10; i++) {
      await tester.tap(i.isEven ? _aboutTab : _moviesTab);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(AboutScreen), findsNothing);
  });
}
