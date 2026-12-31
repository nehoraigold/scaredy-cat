import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

import 'component_harness.dart';

const _label = 'Start';
final _button = find.bySubtype<FilledButton>();
final _surface = find.byType(RaisedSurface);

void main() {
  testWidgets('#199 AC-9, #217 AC-34: an enabled button is a raised capsule '
      'with the button gradient and depth', (tester) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    final surface = tester.widget<RaisedSurface>(_surface);
    expect(surface.gradient, AppGradients.primaryButton);
    expect(surface.depth, AppElevation.button);
    expect(surface.borderRadius, PrimaryActionButton.borderRadius);
    expect(
      find.descendant(of: _surface, matching: _button),
      findsOneWidget,
      reason: 'the button paints its press overlay over the gradient',
    );
  });

  testWidgets('#199 AC-9, #217 AC-35: a disabled button keeps the Material '
      'disabled look, with no gradient or shadow', (tester) async {
    await pumpComponent(
      tester,
      const PrimaryActionButton(label: _label, onPressed: null),
    );

    expect(_surface, findsNothing);
    final fill = tester
        .widget<Material>(
          find.descendant(of: _button, matching: find.byType(Material)),
        )
        .color;
    final scheme = appTheme(tester, _button).colorScheme;
    expect(fill, isNot(scheme.primary));
    expect(fill, isNot(Colors.transparent));
    expect(
      tester
          .widget<Material>(
            find.descendant(of: _button, matching: find.byType(Material)),
          )
          .elevation,
      0,
    );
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
        glyph: AppGlyph.play,
        onPressed: () => taps++,
      ),
    );

    await tester.tap(_button);

    expect(taps, 1);
    expect(_surface, findsOneWidget);
    expect(
      tester.getSemantics(_button),
      isSemantics(label: _label, isButton: true, isEnabled: true),
    );
    semantics.dispose();
  });

  testWidgets('#199 E-5, #217 AC-35: a tap on a disabled button fires '
      'nothing', (tester) async {
    await pumpComponent(
      tester,
      const PrimaryActionButton(label: _label, onPressed: null),
    );

    await tester.tap(_button, warnIfMissed: false);

    expect(tester.takeException(), isNull);
    expect(tester.widget<FilledButton>(_button).enabled, isFalse);
  });
}
