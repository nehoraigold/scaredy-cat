import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import 'movies_screen_harness.dart';

final _header = find.byType(AppHeader);
final _name = find.descendant(
  of: _header,
  matching: find.text(appName, findRichText: true),
);

void _expectOneMixedCaseHeading(WidgetTester tester) {
  expect(_name, findsOneWidget);
  expect(find.bySemanticsLabel(appName), findsOneWidget);
  expect(find.bySemanticsLabel(appNameLead), findsNothing);
  expect(find.bySemanticsLabel(appNameAccent), findsNothing);
}

void main() {
  testWidgets('E-1: the header is the same with and without matches', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpMoviesScreen(tester, SampleMovies.two);
    _expectOneMixedCaseHeading(tester);

    await searchMovies(tester, 'zzz');

    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
    _expectOneMixedCaseHeading(tester);
    semantics.dispose();
  });

  testWidgets('E-2: the logo comes first and the name fills the rest', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    final row = tester.widget<Row>(
      find.descendant(of: _header, matching: find.byType(Row)).first,
    );
    expect(row.children.first, isA<ScaredyCatLogo>());
    expect(row.children.last, isA<Expanded>());
    expect(
      find.descendant(of: find.byType(Expanded), matching: _name),
      findsOneWidget,
    );
  });

  testWidgets('E-3: tapping the header does nothing', (tester) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    await tester.tap(_name);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(_name, findsOneWidget);
  });
}
