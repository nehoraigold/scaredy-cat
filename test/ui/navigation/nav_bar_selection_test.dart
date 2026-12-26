import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/app_destinations.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';

final _movies = appDestinations[0];
final _about = appDestinations.last;

Finder _inBar(Finder finder) =>
    find.descendant(of: find.byType(NavigationBar), matching: finder);

TextStyle _labelStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(_inBar(find.text(label))).text.style!;

Future<void> _pumpApp(WidgetTester tester) =>
    AppHarness(SampleMovies.two).pump(tester);

void main() {
  test('AC-16: every destination has a label and distinct icons', () {
    for (final destination in appDestinations) {
      expect(destination.label, isNotEmpty);
      expect(destination.icon, isNot(destination.selectedIcon));
    }
  });

  testWidgets('AC-11: every tab shows its label, selected or not', (
    tester,
  ) async {
    await _pumpApp(tester);

    for (final destination in appDestinations) {
      expect(_inBar(find.text(destination.label)), findsOneWidget);
    }
  });

  testWidgets('AC-12: the selected tab is filled, the others outlined', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(_inBar(find.byIcon(_movies.selectedIcon)), findsOneWidget);
    expect(_inBar(find.byIcon(_movies.icon)), findsNothing);
    expect(_inBar(find.byIcon(_about.icon)), findsOneWidget);
    expect(_inBar(find.byIcon(_about.selectedIcon)), findsNothing);
  });

  testWidgets('AC-13: tapping a tab moves the fill and the heavier label', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_inBar(find.text(_about.label)));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(_inBar(find.byIcon(_about.selectedIcon)), findsOneWidget);
    expect(_inBar(find.byIcon(_movies.icon)), findsOneWidget);
    final selected = _labelStyle(tester, _about.label);
    final unselected = _labelStyle(tester, _movies.label);
    expect(
      selected.fontWeight!.value,
      greaterThan(unselected.fontWeight!.value),
    );
  });

  testWidgets('AC-15: semantics report the selected tab and every label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);

    for (final (destination, isSelected) in [
      (_movies, true),
      (_about, false),
    ]) {
      final node = tester.getSemantics(_inBar(find.text(destination.label)));
      expect(node, isSemantics(isSelected: isSelected));
      expect(node.label, contains(destination.label));
    }
    semantics.dispose();
  });
}
