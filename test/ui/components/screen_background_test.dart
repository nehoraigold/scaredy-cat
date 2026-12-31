import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

import 'component_harness.dart';

Gradient? _painted(WidgetTester tester) =>
    (tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(ScreenBackground),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration)
        .gradient;

void main() {
  testWidgets('#199 AC-8: with no gradient it paints the background one', (
    tester,
  ) async {
    await pumpComponent(tester, const ScreenBackground(child: Text('Hi')));

    expect(_painted(tester), AppGradients.background);
    expect(find.text('Hi'), findsOneWidget);
  });

  testWidgets('#199: ink, such as a ListTile fill, paints above the gradient', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const ScreenBackground(
        child: ListTile(tileColor: Color(0xFF00FF00), title: Text('Hi')),
      ),
    );

    final inkSurface = find
        .ancestor(of: find.byType(ListTile), matching: find.byType(Material))
        .first;
    final gradient = find
        .descendant(
          of: find.byType(ScreenBackground),
          matching: find.byType(DecoratedBox),
        )
        .first;
    expect(find.descendant(of: gradient, matching: inkSurface), findsOneWidget);
    expect(tester.widget<Material>(inkSurface).type, MaterialType.transparency);
  });

  testWidgets('#199 AC-8: a given gradient is the one it paints', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const ScreenBackground(
        gradient: AppGradients.timerBackground,
        child: Text('Hi'),
      ),
    );

    expect(_painted(tester), AppGradients.timerBackground);
    expect(find.text('Hi'), findsOneWidget);
  });
}
