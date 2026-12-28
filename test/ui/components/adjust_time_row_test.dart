import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';

import 'adjust_time_row_finders.dart';
import 'component_harness.dart';

const _labels = adjustLabels;
const _spoken = [
  'Back 30 seconds',
  'Back 15 seconds',
  'Forward 15 seconds',
  'Forward 30 seconds',
];

Future<List<Duration>> _pumpRow(
  WidgetTester tester, {
  bool canMoveBack = true,
  bool canMoveForward = true,
  double textScale = 1.0,
}) async {
  final adjusted = <Duration>[];
  await pumpComponent(
    tester,
    AdjustTimeRow(
      canMoveBack: canMoveBack,
      canMoveForward: canMoveForward,
      onAdjust: adjusted.add,
    ),
    textScale: textScale,
  );
  return adjusted;
}

void main() {
  testWidgets('AC-1: four buttons in order, one call per tap', (tester) async {
    final adjusted = await _pumpRow(tester);

    final lefts = [for (final l in _labels) tester.getCenter(find.text(l)).dx];
    expect(lefts, orderedEquals([...lefts]..sort()));
    for (final label in _labels) {
      await tester.tap(find.text(label));
    }

    expect(adjusted, AdjustTimeRow.offsets);
    expect(AdjustTimeRow.offsets.map((offset) => offset.inSeconds), [
      -30,
      -15,
      15,
      30,
    ]);
  });

  testWidgets('AC-10: buttons are silent: no feedback, no platform call', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => calls.add(call),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pumpRow(tester);

    for (final label in _labels) {
      await tester.tap(find.text(label));
    }

    final inks = tester.widgetList<InkWell>(find.byType(InkWell));
    expect(inks, hasLength(_labels.length));
    for (final ink in inks) {
      expect(ink.enableFeedback, isFalse);
    }
    expect(
      calls.map((call) => call.method),
      isNot(contains('SystemSound.play')),
    );
    expect(
      calls.map((call) => call.method),
      isNot(contains('HapticFeedback.vibrate')),
    );
  });

  testWidgets('AC-11, #202 AC-32: semantics labels, disabled state and '
      '48 dp targets', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpRow(tester, canMoveBack: false);

    for (final (index, spoken) in _spoken.indexed) {
      final node = find.bySemanticsLabel(spoken);
      expect(node, findsOneWidget);
      expect(
        tester.getSemantics(node),
        isSemantics(
          label: spoken,
          isButton: true,
          hasEnabledState: true,
          isEnabled: index >= 2,
          hasTapAction: index >= 2,
        ),
      );
      expect(find.bySemanticsLabel(_labels[index]), findsNothing);
      final size = tester.getSize(adjustButton(_labels[index]));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });

  testWidgets('AC-12: back and forward buttons follow their flags', (
    tester,
  ) async {
    await _pumpRow(tester, canMoveBack: false);
    expect(_labels.map((l) => isAdjustEnabled(tester, l)), [
      false,
      false,
      true,
      true,
    ]);

    await _pumpRow(tester, canMoveForward: false);
    expect(_labels.map((l) => isAdjustEnabled(tester, l)), [
      true,
      true,
      false,
      false,
    ]);

    final adjusted = await _pumpRow(tester, canMoveForward: false);
    await tester.tap(find.text('+15 s'));
    expect(adjusted, isEmpty);
  });

  testWidgets('AC-9: the announcement and labels carry only times', (
    tester,
  ) async {
    expect(
      AdjustTimeRow.movedTo(const Duration(minutes: 12, seconds: 5)),
      'Moved to 0:12:05',
    );
    const back = AdjustTimeButton(
      offset: Duration(seconds: -30),
      onPressed: null,
    );
    expect(back.semanticsLabel, 'Back 30 seconds');
    expect(back.label, '−30 s');
  });

  testWidgets('E-9: at 200% text the row wraps to two rows of two', (
    tester,
  ) async {
    await _pumpRow(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    final first = tester.getCenter(find.text(_labels[0]));
    expect(tester.getCenter(find.text(_labels[1])).dy, first.dy);
    expect(tester.getCenter(find.text('+15 s')).dy, greaterThan(first.dy));
    expect(tester.getCenter(find.text('+15 s')).dx, first.dx);
  });

  testWidgets('E-9: at 100% text all four share one row', (tester) async {
    await _pumpRow(tester);

    final rows = {
      for (final label in _labels) tester.getCenter(find.text(label)).dy,
    };
    expect(rows, hasLength(1));
  });
}
