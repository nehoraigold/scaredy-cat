import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'component_harness.dart';

const _rowHeight = 70.0;
const _cardWidth = 300.0;
const _indent = 18.0;

final _hairlines = find.byWidgetPredicate(
  (widget) =>
      widget is ColoredBox && widget.color == AppLook.standard.surface.hairline,
  description: 'hairline',
);

List<Widget> _rows(int count) => [
  for (var i = 0; i < count; i++)
    SizedBox(key: ValueKey(i), height: _rowHeight),
];

Future<void> _pump(
  WidgetTester tester,
  DividedCard card, {
  TextDirection direction = TextDirection.ltr,
}) => pumpComponent(
  tester,
  Directionality(
    textDirection: direction,
    child: SizedBox(width: _cardWidth, child: card),
  ),
);

void main() {
  for (final count in [1, 2, 4]) {
    testWidgets('a vertical card of $count rows draws ${count - 1} lines, '
        'each added to the height', (tester) async {
      await _pump(tester, DividedCard(children: _rows(count)));

      expect(find.byType(AppCard), findsOneWidget);
      expect(_hairlines, findsNWidgets(count - 1));
      for (var i = 0; i < count; i++) {
        expect(tester.getSize(find.byKey(ValueKey(i))).height, _rowHeight);
      }
      expect(
        tester.getSize(find.byType(DividedCard)).height,
        count * _rowHeight + (count - 1),
      );
    });

    testWidgets('a horizontal card of $count cells draws ${count - 1} '
        'full-height lines, each added to the width', (tester) async {
      await _pump(
        tester,
        DividedCard(axis: Axis.horizontal, children: _rows(count)),
      );

      expect(_hairlines, findsNWidgets(count - 1));
      final cellWidth = (_cardWidth - (count - 1)) / count;
      for (var i = 0; i < count; i++) {
        expect(tester.getSize(find.byKey(ValueKey(i))).width, cellWidth);
      }
      for (final line in _hairlines.evaluate()) {
        expect(
          (line.renderObject! as RenderBox).size,
          const Size(1, _rowHeight),
        );
      }
    });
  }

  testWidgets('each vertical line starts at the indent and runs to the end '
      'edge, 1 dp high', (tester) async {
    await _pump(
      tester,
      DividedCard(dividerIndent: _indent, children: _rows(2)),
    );

    final line = tester.getRect(_hairlines);
    final card = tester.getRect(find.byType(DividedCard));
    expect(line.left, card.left + _indent);
    expect(line.right, card.right);
    expect(line.height, 1);
    expect(line.top, tester.getBottomLeft(find.byKey(const ValueKey(0))).dy);
  });

  testWidgets('right to left, the indent is on the right', (tester) async {
    await _pump(
      tester,
      DividedCard(dividerIndent: _indent, children: _rows(2)),
      direction: TextDirection.rtl,
    );

    final line = tester.getRect(_hairlines);
    final card = tester.getRect(find.byType(DividedCard));
    expect(line.left, card.left);
    expect(line.right, card.right - _indent);
  });

  testWidgets('a card with no children draws no lines', (tester) async {
    await _pump(tester, const DividedCard(children: []));

    expect(tester.takeException(), isNull);
    expect(_hairlines, findsNothing);
  });
}
