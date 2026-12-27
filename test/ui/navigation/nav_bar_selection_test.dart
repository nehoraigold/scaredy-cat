import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glass_tab.dart';
import 'package:scaredy_cat/ui/navigation/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../find_glyph.dart';

final _movies = appDestinations[0];
final _about = appDestinations.last;

Finder _inBar(Finder finder) =>
    find.descendant(of: find.byType(GlassTabBar), matching: finder);

TextStyle _labelStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(_inBar(find.text(label))).text.style!;

Color? _pillOf(WidgetTester tester, String label) {
  final tab = find.ancestor(
    of: find.text(label),
    matching: find.byType(GlassTab),
  );
  final ink = tester.widget<Ink>(
    find.descendant(of: tab, matching: find.byType(Ink)),
  );
  return (ink.decoration! as BoxDecoration).color;
}

Future<void> _pumpApp(WidgetTester tester) =>
    AppHarness(SampleMovies.two).pump(tester);

void main() {
  test('AC-16, #200: every destination has a label and its own glyph', () {
    expect(appDestinations.map((tab) => tab.glyph), [
      AppGlyph.movies,
      AppGlyph.settings,
      AppGlyph.about,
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

    expect(_pillOf(tester, _movies.label), AppGlassColors.tabPill);
    expect(_pillOf(tester, _about.label), isNull);
  });

  testWidgets('AC-13: tapping a tab moves the pill and the heavier label', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_inBar(find.text(_about.label)));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(_pillOf(tester, _about.label), AppGlassColors.tabPill);
    expect(_pillOf(tester, _movies.label), isNull);
    final selected = _labelStyle(tester, _about.label);
    final unselected = _labelStyle(tester, _movies.label);
    expect(selected.fontWeight, FontWeight.w700);
    expect(unselected.fontWeight, FontWeight.w500);
    expect(selected.color, AppGlassColors.tabSelected);
    expect(unselected.color, AppGlassColors.tabUnselected);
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
