import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/cell_pill.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';

List<AppDestination> _destinations(int count) => [
  for (var index = 0; index < count; index++)
    AppDestination(
      label: 'T$index',
      glyph: AppGlyph.movies,
      builder: (_) => const SizedBox(),
    ),
];

Future<void> _pumpBar(
  WidgetTester tester, {
  required int count,
  required int selected,
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  MaterialApp(
    home: Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: GlassTabBar(
          destinations: _destinations(count),
          selectedIndex: selected,
          position: AlwaysStoppedAnimation(selected.toDouble()),
          onSelected: (_) {},
        ),
      ),
    ),
  ),
);

Rect _pill(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(CellPill),
    matching: find.byType(DecoratedBox),
  ),
);

Rect _cell(WidgetTester tester, int index) => tester.getRect(
  find.ancestor(of: find.text('T$index'), matching: find.byType(GlassTab)),
);

// The Row places RTL cells by repeated subtraction, so edges can differ from
// the pill's by rounding noise far below a pixel.
void _expectSameRect(Rect actual, Rect expected) {
  for (final (edge, value, target) in [
    ('left', actual.left, expected.left),
    ('top', actual.top, expected.top),
    ('right', actual.right, expected.right),
    ('bottom', actual.bottom, expected.bottom),
  ]) {
    expect(value, moreOrLessEquals(target, epsilon: 1e-9), reason: edge);
  }
}

void main() {
  for (final direction in TextDirection.values) {
    for (var count = 1; count <= 4; count++) {
      testWidgets('E-1: with $count tabs, ${direction.name}, the pill covers '
          'exactly the selected cell', (tester) async {
        for (var index = 0; index < count; index++) {
          await _pumpBar(
            tester,
            count: count,
            selected: index,
            direction: direction,
          );
          await tester.pumpAndSettle();
          _expectSameRect(_pill(tester), _cell(tester, index));
        }
      });
    }
  }

  testWidgets('E-1: in RTL the first cell is on the right', (tester) async {
    await _pumpBar(tester, count: 3, selected: 0, direction: TextDirection.rtl);

    expect(_pill(tester).center.dx, greaterThan(_cell(tester, 2).center.dx));
  });

  testWidgets('a newly built bar shows its pill in place, with no slide', (
    tester,
  ) async {
    await _pumpBar(tester, count: 3, selected: 2);

    expect(_pill(tester), _cell(tester, 2));
    expect(await tester.pumpAndSettle(), 1);
  });
}
