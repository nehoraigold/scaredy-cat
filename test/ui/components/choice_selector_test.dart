import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/choices/sliding_pill.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../pressed_fill_probe.dart';
import 'component_harness.dart';

const _labels = ['One', 'Two', 'Three'];

Future<List<int>> _pump(
  WidgetTester tester, {
  int selected = 0,
  List<String> labels = _labels,
  double textScale = 1.0,
}) async {
  final chosen = <int>[];
  await pumpComponent(
    tester,
    SizedBox(
      width: 300,
      child: ChoiceSelector(
        semanticLabel: 'Group',
        labels: labels,
        selectedIndex: selected,
        onSelected: chosen.add,
      ),
    ),
    textScale: textScale,
  );
  return chosen;
}

Finder _option(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(ChoiceSelectorOption),
);

Rect _pill(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(SlidingPill),
    matching: find.byType(DecoratedBox),
  ),
);

Color? _ink(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  for (var selected = 0; selected < _labels.length; selected++) {
    testWidgets('AC-27: with option $selected selected the pill covers it', (
      tester,
    ) async {
      await _pump(tester, selected: selected);

      expect(_pill(tester), tester.getRect(_option(_labels[selected])));
    });
  }

  testWidgets('AC-27: tapping another option reports its index, and the '
      'selected one reports nothing', (tester) async {
    final chosen = await _pump(tester, selected: 1);

    await tester.tap(find.text('Three'));
    await tester.tap(find.text('Two'));
    await tester.tap(find.text('One'));

    expect(chosen, [2, 0]);
  });

  testWidgets('AC-27: the selected label has the selected ink', (tester) async {
    await _pump(tester, selected: 1);
    final onPrimary = appTheme(tester, find.text('Two')).colorScheme.onPrimary;

    expect(_ink(tester, 'Two'), onPrimary);
    expect(_ink(tester, 'One'), AppLook.standard.surface.selectorLabel);
    await _pump(tester, selected: 0);
    await tester.pumpAndSettle();
    expect(_ink(tester, 'One'), onPrimary);
    expect(_ink(tester, 'Two'), AppLook.standard.surface.selectorLabel);
  });

  testWidgets('AC-27: a press shows the row pressed fill', (tester) async {
    await _pump(tester);

    await expectPressFades(
      tester,
      target: _option('Two'),
      fill: pressedFillIn(_option('Two')),
      full: AppLook.standard.surface.rowPressed,
    );
  });

  testWidgets('AC-27: two options also work', (tester) async {
    final chosen = await _pump(tester, labels: const ['A', 'B'], selected: 1);

    expect(_pill(tester), tester.getRect(_option('B')));
    await tester.tap(find.text('A'));
    expect(chosen, [0]);
  });

  testWidgets('#330: at 2x text a label wraps between words, never inside '
      'one', (tester) async {
    const label = 'At scare';
    await _pump(
      tester,
      labels: const [label, '3 s', '5 s', '10 s'],
      textScale: 2,
    );

    final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
    double lineTop(int index) => paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: index, extentOffset: index + 1),
        )
        .single
        .top;
    const scareStart = 'At '.length;
    expect(lineTop(scareStart), greaterThan(lineTop(0)));
    expect(lineTop(label.length - 1), lineTop(scareStart));
    expect(tester.takeException(), isNull);
  });
}
