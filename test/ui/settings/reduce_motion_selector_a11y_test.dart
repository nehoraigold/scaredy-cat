import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_selector_row.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'display_motion_harness.dart';

const _options = [autoOption, onOption, offOption];

Finder _optionCell(String label) => find.ancestor(
  of: reduceMotionOption(label),
  matching: find.byType(ChoiceSelectorOption),
);

void _expectRadios(WidgetTester tester, {required String checked}) {
  for (final label in _options) {
    expect(
      tester.getSemantics(_optionCell(label)),
      isSemantics(
        label: label,
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: label == checked,
        isButton: true,
        hasTapAction: true,
      ),
    );
  }
}

void main() {
  testWidgets('AC-9: one radio group named Reduce motion holds three radio '
      'nodes, and a semantics tap selects', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDisplayMotion(tester);

    final group = tester.getSemantics(
      inReduceMotionRow(find.byType(ChoiceSelector)),
    );
    expect(group.role, SemanticsRole.radioGroup);
    expect(group.label, ReduceMotionSelectorRow.title);
    final radios = <SemanticsNode>[];
    group.visitChildren((child) {
      radios.add(child);
      return true;
    });
    expect(radios.map((node) => node.label), _options);
    _expectRadios(tester, checked: autoOption);

    tester.semantics.tap(find.semantics.byLabel(onOption));
    await tester.pumpAndSettle();
    _expectRadios(tester, checked: onOption);
    semantics.dispose();
  });

  testWidgets('AC-9: the row is not merged into one node and has no extra '
      'tap node', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDisplayMotion(tester);

    final title = tester.getSemantics(
      inReduceMotionRow(find.text(ReduceMotionSelectorRow.title)),
    );
    expect(title.label, contains(ReduceMotionSelectorRow.helpText));
    expect(title, isNot(isSemantics(hasTapAction: true)));
    expect(
      find.semantics
          .byAction(SemanticsAction.tap)
          .evaluate()
          .where((node) => _options.contains(node.label)),
      hasLength(3),
    );
    semantics.dispose();
  });

  testWidgets('AC-10: each option is at least 44 by 44 at 1x', (tester) async {
    await pumpDisplayMotion(tester);

    for (final label in _options) {
      final size = tester.getSize(_optionCell(label));
      expect(size.height, greaterThanOrEqualTo(AppSizes.selectorOption));
      expect(size.width, greaterThanOrEqualTo(AppSizes.selectorOption));
    }
  });

  // At 2x a label is 36 dp tall and still fits the 44 dp option, as in the
  // approved 2x mockup, so the track only grows once text outgrows it.
  for (final scale in [2.0, 3.0]) {
    testWidgets('AC-10: at ${scale}x text the options stay side by side, '
        'nothing overflows and the track holds its labels', (tester) async {
      await pumpDisplayMotion(tester);
      final track = inReduceMotionRow(find.byType(ChoiceSelector));
      final height1x = tester.getSize(track).height;

      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final tops = {
        for (final label in _options) tester.getTopLeft(_optionCell(label)).dy,
      };
      expect(tops, hasLength(1));
      for (final label in _options) {
        final text = reduceMotionOption(label);
        expect(
          tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
          isFalse,
        );
        expect(
          tester
              .getRect(_optionCell(label))
              .contains(
                tester.getRect(text).bottomCenter - const Offset(0, 0.5),
              ),
          isTrue,
        );
      }
      final grown = tester.getSize(track).height;
      expect(grown, scale > 2 ? greaterThan(height1x) : height1x);
    });
  }
}
