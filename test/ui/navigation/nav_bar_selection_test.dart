import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/cell_pill.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../find_glyph.dart';

final _movies = appDestinations[0];
final _settings = appDestinations.last;

Finder _inBar(Finder finder) =>
    find.descendant(of: find.byType(GlassTabBar), matching: finder);

TextStyle _labelStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(_inBar(find.text(label))).text.style!;

Rect _cellOf(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(GlassTab)),
);

final _pill = find.descendant(
  of: _inBar(find.byType(CellPill)),
  matching: find.byType(DecoratedBox),
);

void _expectPillOn(WidgetTester tester, String label) {
  expect(_inBar(find.byType(CellPill)), findsOneWidget);
  expect(tester.getRect(_pill), _cellOf(tester, label));
  final pill = tester.widget<DecoratedBox>(_pill);
  expect(
    (pill.decoration as BoxDecoration).color,
    AppLook.standard.glass.tabPill,
  );
}

Future<void> _pumpApp(WidgetTester tester) =>
    AppHarness(SampleMovies.two).pump(tester);

void main() {
  test('AC-16, #200: every destination has a label and its own glyph', () {
    expect(appDestinations.map((tab) => tab.glyph), [
      AppGlyph.movies,
      AppGlyph.settings,
    ]);
    for (final destination in appDestinations) {
      expect(destination.label, isNotEmpty);
    }
  });

  testWidgets('AC-11: every tab shows its label, selected or not', (
    tester,
  ) async {
    await _pumpApp(tester);

    for (final destination in appDestinations) {
      expect(_inBar(find.text(destination.label)), findsOneWidget);
      expect(_inBar(findGlyph(destination.glyph)), findsOneWidget);
    }
  });

  testWidgets('AC-12, #200: only the selected tab sits in the pill', (
    tester,
  ) async {
    await _pumpApp(tester);

    _expectPillOn(tester, _movies.label);
  });

  testWidgets('AC-13: tapping a tab moves the pill and the heavier label', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_inBar(find.text(_settings.label)));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    _expectPillOn(tester, _settings.label);
    final selected = _labelStyle(tester, _settings.label);
    final unselected = _labelStyle(tester, _movies.label);
    expect(selected.fontWeight, FontWeight.w700);
    expect(unselected.fontWeight, FontWeight.w500);
    expect(selected.color, AppLook.standard.glass.tabSelected);
    expect(unselected.color, AppLook.standard.glass.tabUnselected);
  });

  testWidgets('AC-15: semantics report the selected tab and every label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);

    for (final (destination, isSelected) in [
      (_movies, true),
      (_settings, false),
    ]) {
      final node = tester.getSemantics(_inBar(find.text(destination.label)));
      expect(node, isSemantics(isSelected: isSelected, isButton: true));
      expect(node.label, contains(destination.label));
    }
    semantics.dispose();
  });

  testWidgets('#200: every tab is at least 48 dp each way', (tester) async {
    await _pumpApp(tester);

    for (final tab in tester.widgetList<GlassTab>(find.byType(GlassTab))) {
      final size = tester.getSize(find.byWidget(tab));
      expect(size.width, greaterThanOrEqualTo(48), reason: tab.label);
      expect(size.height, greaterThanOrEqualTo(48), reason: tab.label);
    }
  });
}
