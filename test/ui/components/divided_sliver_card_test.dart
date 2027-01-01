import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/divided_sliver_card.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'component_harness.dart';

const _rowHeight = 70.0;
const _indent = 18.0;

final _hairlines = find.byWidgetPredicate(
  (widget) =>
      widget is ColoredBox && widget.color == AppLook.standard.surface.hairline,
  description: 'hairline',
);

Finder _row(int index) => find.byKey(ValueKey(index));

Future<void> _pump(WidgetTester tester, int count) => pumpComponent(
  tester,
  SizedBox(
    width: 300,
    height: 600,
    child: CustomScrollView(
      slivers: [
        DividedSliverCard(
          itemCount: count,
          dividerIndent: _indent,
          itemBuilder: (_, index) =>
              SizedBox(key: ValueKey(index), height: _rowHeight),
        ),
      ],
    ),
  ),
);

/// The corners of the clip around row [index], or null if it has none.
BorderRadius? _clipOf(WidgetTester tester, int index) {
  final clips = find.ancestor(
    of: _row(index),
    matching: find.byType(ClipRRect),
  );
  if (clips.evaluate().isEmpty) return null;
  return tester.widget<ClipRRect>(clips.first).borderRadius as BorderRadius;
}

void main() {
  final card = AppCard.borderRadius;

  testWidgets('#326 AC-23: one row has no hairline, and both its top and '
      'bottom corners are clipped', (tester) async {
    await _pump(tester, 1);

    expect(_hairlines, findsNothing);
    expect(_clipOf(tester, 0), card);
  });

  testWidgets('#326 AC-23: two rows have exactly one hairline between them, '
      'starting at the indent', (tester) async {
    await _pump(tester, 2);

    expect(_hairlines, findsOneWidget);
    final line = tester.getRect(_hairlines);
    expect(line.top, tester.getRect(_row(0)).bottom);
    expect(line.bottom, tester.getRect(_row(1)).top);
    expect(line.left, tester.getRect(_row(0)).left + _indent);
    expect(line.height, 1);
  });

  testWidgets('#326 AC-24: the first and last rows are clipped to the card '
      'corners, so a pressed fill stays inside them', (tester) async {
    await _pump(tester, 3);

    expect(
      _clipOf(tester, 0),
      BorderRadius.only(topLeft: card.topLeft, topRight: card.topRight),
    );
    expect(_clipOf(tester, 1), isNull);
    expect(
      _clipOf(tester, 2),
      BorderRadius.only(
        bottomLeft: card.bottomLeft,
        bottomRight: card.bottomRight,
      ),
    );
  });

  testWidgets('#326: only the first row draws the top-edge highlight', (
    tester,
  ) async {
    await _pump(tester, 3);

    final highlights = find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          widget.foregroundPainter is TopEdgeHighlightPainter,
    );
    expect(highlights, findsOneWidget);
    expect(find.descendant(of: highlights, matching: _row(0)), findsOneWidget);
  });

  testWidgets('#326: the card paints the AppCard gradient and shadow', (
    tester,
  ) async {
    await _pump(tester, 2);

    final sliver = tester.widget<DecoratedSliver>(find.byType(DecoratedSliver));
    final context = tester.element(find.byType(DividedSliverCard));
    final decoration = sliver.decoration as BoxDecoration;
    expect(decoration.gradient, AppCard.gradientOf(context));
    expect(decoration.borderRadius, AppCard.borderRadius);
    expect(decoration.boxShadow, AppCard.depthOf(context).shadow);
  });

  testWidgets('#326 AC-27: no items builds no rows and throws nothing', (
    tester,
  ) async {
    await _pump(tester, 0);

    expect(tester.takeException(), isNull);
    expect(
      find.byType(SizedBox).evaluate().where((e) => e.widget.key != null),
      isEmpty,
    );
    expect(_hairlines, findsNothing);
  });
}
