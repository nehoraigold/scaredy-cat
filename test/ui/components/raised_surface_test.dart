import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

import 'component_harness.dart';

final _radius = BorderRadius.circular(AppRadius.raisedCard);
final _surface = find.byType(RaisedSurface);

List<BoxDecoration> _decorations(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _surface, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration as BoxDecoration)
    .toList();

TopEdgeHighlightPainter _highlight(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: _surface, matching: find.byType(CustomPaint)),
    )
    .map((paint) => paint.foregroundPainter)
    .whereType<TopEdgeHighlightPainter>()
    .single;

void main() {
  testWidgets('#217 AC-4: RaisedSurface draws its depth outside the shape, '
      'its gradient inside, and the highlight along the top edge', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      RaisedSurface(
        gradient: AppLook.standard.gradients.primaryButton,
        depth: AppLook.standard.elevation.button,
        borderRadius: _radius,
        child: const SizedBox(width: 200, height: 58),
      ),
    );

    final [outer, fill] = _decorations(tester);
    expect(outer.boxShadow, AppLook.standard.elevation.button.shadow);
    expect(outer.boxShadow!.single.blurStyle, BlurStyle.outer);
    expect(outer.borderRadius, _radius);
    expect(fill.gradient, AppLook.standard.gradients.primaryButton);
    expect(fill.border, isNull, reason: 'a raised surface has no edge');
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      _radius,
    );
    final highlight = _highlight(tester);
    expect(highlight.color, AppLook.standard.elevation.button.highlight);
    expect(highlight.borderRadius, _radius);
    expect(highlight.inset, 0);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('#217 AC-4: AppCard is the card gradient and depth at radius '
      '26, and clips its child', (tester) async {
    await pumpComponent(
      tester,
      const AppCard(child: SizedBox(width: 200, height: 80)),
    );

    final surface = tester.widget<RaisedSurface>(_surface);
    expect(surface.gradient, AppLook.standard.gradients.card);
    expect(surface.depth, AppLook.standard.elevation.card);
    expect(surface.borderRadius, BorderRadius.circular(26));
    expect(AppCard.borderRadius, _radius);
    final clip = find.descendant(
      of: _surface,
      matching: find.byType(ClipRRect),
    );
    expect(tester.widget<ClipRRect>(clip).borderRadius, _radius);
    expect(
      find.descendant(of: clip, matching: find.byType(SizedBox)),
      findsWidgets,
      reason: 'the child sits inside the clip',
    );
  });

  test('#217 AC-4: every raised depth casts its shadow outside the shape', () {
    for (final depth in [
      AppLook.standard.elevation.card,
      AppLook.standard.elevation.button,
      AppLook.standard.elevation.glass,
    ]) {
      expect(depth.shadow.single.blurStyle, BlurStyle.outer);
    }
  });

  testWidgets('the highlight is a line inside the top edge, in its color', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const AppCard(child: SizedBox(width: 200, height: 80)),
    );

    expect(
      find.descendant(of: _surface, matching: find.byType(CustomPaint)).first,
      paints..path(color: AppLook.standard.elevation.card.highlight),
    );
  });

  test('the highlight repaints only when its shape or color changes', () {
    final painter = TopEdgeHighlightPainter(
      borderRadius: _radius,
      color: AppLook.standard.elevation.card.highlight,
    );

    expect(
      painter.shouldRepaint(
        TopEdgeHighlightPainter(
          borderRadius: _radius,
          color: AppLook.standard.elevation.card.highlight,
        ),
      ),
      isFalse,
    );
    expect(
      painter.shouldRepaint(
        TopEdgeHighlightPainter(
          borderRadius: _radius,
          color: AppLook.standard.elevation.button.highlight,
        ),
      ),
      isTrue,
    );
    expect(
      painter.shouldRepaint(
        TopEdgeHighlightPainter(
          borderRadius: _radius,
          color: AppLook.standard.elevation.card.highlight,
          inset: 1,
        ),
      ),
      isTrue,
    );
  });
}
