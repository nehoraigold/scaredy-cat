import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

import '../record_platform_messages.dart';
import 'component_harness.dart';

final _radius = BorderRadius.circular(AppRadius.raisedCard);
final _surface = find.byType(GlassSurface);

Future<void> _pump(
  WidgetTester tester, {
  GlassTint tint = GlassTint.plain,
  VoidCallback? onTap,
}) => pumpComponent(
  tester,
  GlassSurface(
    borderRadius: _radius,
    tint: tint,
    onTap: onTap,
    child: const SizedBox(width: 200, height: 56),
  ),
);

List<BoxDecoration> _decorations(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _surface, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration as BoxDecoration)
    .toList();

Gradient? _paintedGradient(WidgetTester tester) =>
    _decorations(tester).map((box) => box.gradient).nonNulls.single;

void main() {
  for (final tint in GlassTint.values) {
    testWidgets('AC-30: $tint blurs, then saturates, behind a translucent '
        'tint by default', (tester) async {
      await _pump(tester, tint: tint);

      final backdrop = tester.widget<BackdropFilter>(
        find.descendant(of: _surface, matching: find.byType(BackdropFilter)),
      );
      expect(backdrop.filter, GlassSurface.backdrop);
      expect(_paintedGradient(tester), tint.gradientIn(AppLook.standard));
      expect(
        _decorations(tester)[1].border,
        Border.fromBorderSide(tint.edgeIn(AppLook.standard)),
      );
    });

    testWidgets('AC-30: $tint paints solid with no blur at high contrast', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pump(tester, tint: tint);

      expect(find.byType(BackdropFilter), findsNothing);
      expect(_paintedGradient(tester), tint.solidGradientIn(AppLook.standard));
    });
  }

  test('#200: plain and accent glass have their own edges', () {
    expect(
      GlassTint.plain.edgeIn(AppLook.standard),
      AppLook.standard.elevation.glassEdge,
    );
    expect(
      GlassTint.accent.edgeIn(AppLook.standard),
      AppLook.standard.elevation.glassAccentEdge,
    );
  });

  testWidgets('AC-30, #200: the outer shadow, the top highlight and the '
      'corners come from the tokens', (tester) async {
    await _pump(tester);

    final decorations = _decorations(tester);
    expect(
      decorations.first.boxShadow,
      AppLook.standard.elevation.glass.shadow,
    );
    expect(
      decorations.first.boxShadow!.single.blurStyle,
      BlurStyle.outer,
      reason: 'a shadow under see-through glass would darken it',
    );
    expect(decorations.first.borderRadius, _radius);
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      _radius,
    );
    final highlight = tester
        .widgetList<CustomPaint>(
          find.descendant(of: _surface, matching: find.byType(CustomPaint)),
        )
        .map((paint) => paint.foregroundPainter)
        .whereType<TopEdgeHighlightPainter>()
        .single;
    expect(highlight.borderRadius, _radius);
    expect(highlight.inset, GlassTint.plain.edgeIn(AppLook.standard).width);
    expect(highlight.color, AppLook.standard.elevation.glass.highlight);
    expect(
      find.descendant(of: _surface, matching: find.byType(CustomPaint)).first,
      paints..path(color: AppLook.standard.elevation.glass.highlight),
    );
  });

  testWidgets('AC-31: with onTap the whole shape taps once, silently, with '
      'no splash', (tester) async {
    var taps = 0;
    await _pump(tester, onTap: () => taps++);
    final calls = recordPlatformCalls(tester);

    final ink = tester.widget<InkWell>(find.byType(InkWell));
    expect(ink.enableFeedback, isFalse);
    expect(ink.splashFactory, NoSplash.splashFactory);
    expect(ink.borderRadius, _radius);
    await tester.tapAt(tester.getTopLeft(_surface) + const Offset(4, 4));
    await tester.tap(_surface);
    await tester.pumpAndSettle();

    expect(taps, 2);
    expect(calls, isEmpty);
  });

  testWidgets('AC-31: without onTap there is no tap target or button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    expect(find.byType(InkWell), findsNothing);
    expect(
      tester.getSemantics(_surface),
      isNot(matchesSemantics(isButton: true)),
    );
    semantics.dispose();
  });
}
