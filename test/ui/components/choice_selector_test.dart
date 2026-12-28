import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choice_selector.dart';
import 'package:scaredy_cat/ui/components/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/sliding_pill.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../pressed_fill_probe.dart';
import 'component_harness.dart';

const _labels = ['One', 'Two', 'Three'];

Future<List<int>> _pump(
  WidgetTester tester, {
  int selected = 0,
  List<String> labels = _labels,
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
    expect(_ink(tester, 'One'), AppSurfaceColors.selectorLabel);
    await _pump(tester, selected: 0);
    await tester.pumpAndSettle();
    expect(_ink(tester, 'One'), onPrimary);
    expect(_ink(tester, 'Two'), AppSurfaceColors.selectorLabel);
  });

  testWidgets('AC-27: a press shows the row pressed fill', (tester) async {
    await _pump(tester);

    await expectPressFades(
      tester,
      target: _option('Two'),
      fill: pressedFillIn(_option('Two')),
      full: AppSurfaceColors.rowPressed,
    );
  });

  testWidgets('AC-27: two options also work', (tester) async {
    final chosen = await _pump(tester, labels: const ['A', 'B'], selected: 1);

    expect(_pill(tester), tester.getRect(_option('B')));
    await tester.tap(find.text('A'));
    expect(chosen, [0]);
  });
}
