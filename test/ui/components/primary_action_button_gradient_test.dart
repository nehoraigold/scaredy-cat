import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

import 'component_harness.dart';

const _label = 'Start';
final _button = find.bySubtype<FilledButton>();
final _ink = find.descendant(of: _button, matching: find.byType(Ink));

Gradient? _inkGradient(WidgetTester tester) =>
    (tester.widget<Ink>(_ink).decoration as BoxDecoration?)?.gradient;

void main() {
  testWidgets('#199 AC-9: an enabled button paints the button gradient', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(_ink, findsOneWidget);
    expect(_inkGradient(tester), AppGradients.primaryButton);
  });

  testWidgets('#199 AC-9: a disabled button keeps the Material disabled look', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const PrimaryActionButton(label: _label, onPressed: null),
    );

    expect(_ink, findsNothing);
    final fill = tester
        .widget<Material>(
          find.descendant(of: _button, matching: find.byType(Material)),
        )
        .color;
    expect(fill, isNot(appTheme(tester, _button).colorScheme.primary));
  });

  testWidgets('#199 AC-10: a tap fires once, the label keeps its semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpComponent(
      tester,
      PrimaryActionButton(
        label: _label,
        icon: Icons.play_arrow_rounded,
        onPressed: () => taps++,
      ),
    );

    await tester.tap(_button);

    expect(taps, 1);
    expect(_inkGradient(tester), AppGradients.primaryButton);
    expect(
      tester.getSemantics(_button),
      isSemantics(label: _label, isButton: true, isEnabled: true),
    );
    semantics.dispose();
  });

  testWidgets('#199 E-5: a tap on a disabled button fires nothing', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const PrimaryActionButton(label: _label, onPressed: null),
    );

    await tester.tap(_button, warnIfMissed: false);

    expect(tester.takeException(), isNull);
    expect(tester.widget<FilledButton>(_button).enabled, isFalse);
  });
}
