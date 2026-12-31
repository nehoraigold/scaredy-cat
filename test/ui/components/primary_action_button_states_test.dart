import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'component_harness.dart';

const _label = 'Start movie';
final _button = find.bySubtype<FilledButton>();

Color? _fill(WidgetTester tester) => tester
    .widget<Material>(
      find.descendant(of: _button, matching: find.byType(Material)),
    )
    .color;

double _height(WidgetTester tester) => tester.getSize(_button).height;

void _expectLabelFits(WidgetTester tester, String label) {
  expect(tester.takeException(), isNull);
  final text = find.text(label);
  expect(tester.renderObject<RenderParagraph>(text).didExceedMaxLines, isFalse);
  final buttonRect = tester.getRect(_button);
  final textRect = tester.getRect(text);
  expect(buttonRect.contains(textRect.topLeft), isTrue);
  expect(
    buttonRect.contains(textRect.bottomRight - const Offset(1, 1)),
    isTrue,
  );
}

Widget _buttonWith(VoidCallback? onPressed) =>
    PrimaryActionButton(label: _label, onPressed: onPressed);

void main() {
  testWidgets('AC-5: at 2x text a long label grows the button, not clips', (
    tester,
  ) async {
    const label = 'Start the movie now';
    await pumpComponent(
      tester,
      PrimaryActionButton(label: label, onPressed: () {}),
      textScale: 2,
    );

    _expectLabelFits(tester, label);
    expect(_height(tester), greaterThanOrEqualTo(AppSizes.actionButton));
  });

  testWidgets('AC-8: a null callback disables it and changes its colors', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, _buttonWith(() {}));
    final enabledFill = _fill(tester);

    await pumpComponent(tester, _buttonWith(null));
    await tester.tap(_button, warnIfMissed: false);

    expect(tester.takeException(), isNull);
    expect(tester.getSemantics(_button), isSemantics(isEnabled: false));
    expect(_fill(tester), isNot(enabledFill));
    semantics.dispose();
  });

  testWidgets('AC-23: five quick taps run the callback five times', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(tester, _buttonWith(() => taps++));

    for (var i = 0; i < 5; i++) {
      await tester.tap(_button);
    }

    expect(tester.takeException(), isNull);
    expect(taps, 5);
  });

  testWidgets('AC-24: an empty label builds at the minimum height', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: '', onPressed: () {}),
    );

    expect(tester.takeException(), isNull);
    expect(_height(tester), greaterThanOrEqualTo(AppSizes.actionButton));
  });

  testWidgets('AC-25: a 60 character label wraps without overflow', (
    tester,
  ) async {
    final label = 'A very long call to action ' * 3;
    final sixty = label.substring(0, 60);
    await pumpComponent(
      tester,
      PrimaryActionButton(label: sixty, onPressed: () {}),
    );

    _expectLabelFits(tester, sixty);
  });

  testWidgets('AC-26: enabled, then disabled, then enabled again on rebuild', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final states = <bool?>[];
    for (final onPressed in [() {}, null, () {}]) {
      await pumpComponent(tester, _buttonWith(onPressed));
      states.add(tester.widget<FilledButton>(_button).enabled);
    }

    expect(states, [true, false, true]);
    expect(tester.getSemantics(_button), isSemantics(isEnabled: true));
    semantics.dispose();
  });
}
