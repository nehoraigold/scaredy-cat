import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

import '../record_platform_messages.dart';
import '../theme/glass_backdrops.dart';
import 'component_harness.dart';

final _radius = BorderRadius.circular(AppRadius.card);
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

Gradient? _paintedGradient(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _surface, matching: find.byType(DecoratedBox)),
    )
    .map((box) => (box.decoration as BoxDecoration).gradient)
    .nonNulls
    .single;

void main() {
  for (final tint in GlassTint.values) {
    final (translucent, solid) = glassGradients[tint]!;

    testWidgets('AC-30: $tint blurs behind a translucent tint by default', (
      tester,
    ) async {
      await _pump(tester, tint: tint);

      expect(
        find.descendant(of: _surface, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(_paintedGradient(tester), translucent);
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
      expect(_paintedGradient(tester), solid);
    });
  }

  testWidgets('AC-30: the shadow, edge and corners come from the tokens', (
    tester,
  ) async {
    await _pump(tester);

    final decorations = tester
        .widgetList<DecoratedBox>(
          find.descendant(of: _surface, matching: find.byType(DecoratedBox)),
        )
        .map((box) => box.decoration as BoxDecoration)
        .toList();
    expect(decorations.first.boxShadow, AppElevation.floatingShadow);
    expect(decorations.first.borderRadius, _radius);
    expect(
      decorations[1].border,
      const Border.fromBorderSide(AppElevation.glassEdge),
    );
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      _radius,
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
