import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/components/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../pressed_fill_probe.dart';
import '../record_platform_messages.dart';
import 'component_harness.dart';

const _rowHeight = 80.0;

Widget _row(VoidCallback onTap) => CardRowInk(
  onTap: onTap,
  child: const SizedBox(height: _rowHeight, child: Text('Row')),
);

Widget _scrollingRows(VoidCallback onTap) => SizedBox(
  height: _rowHeight * 3,
  child: ListView(children: [for (var i = 0; i < 10; i++) _row(onTap)]),
);

double _fillAlpha(WidgetTester tester, Finder scope) =>
    paintedFillColor(tester, pressedFillIn(scope, first: true)).a;

void main() {
  testWidgets('AC-2c: each button pressed color equals the Material pressed '
      'overlay it replaces', (tester) async {
    await pumpComponent(tester, const SizedBox.shrink());
    final colors = appTheme(tester, find.byType(SizedBox)).colorScheme;
    Color materialPressed(ButtonStyle style) =>
        style.overlayColor!.resolve({WidgetState.pressed})!;

    final filled = FilledButton.styleFrom(foregroundColor: colors.onPrimary);
    final outlined = OutlinedButton.styleFrom(
      foregroundColor: colors.onSurface,
    );
    expect(AppSurfaceColors.primaryPressed, materialPressed(filled));
    expect(AppSurfaceColors.secondaryPressed, materialPressed(outlined));
  });

  testWidgets('AC-2d: pressing scales nothing, and buttons and rows paint no '
      'splash', (tester) async {
    await pumpComponent(
      tester,
      Column(
        children: [
          _row(() {}),
          PrimaryActionButton(label: 'Start', onPressed: () {}),
        ],
      ),
    );
    final press = await tester.startGesture(tester.getCenter(find.text('Row')));
    await tester.pumpAndSettle();

    for (final control in [CardRowInk, PrimaryActionButton]) {
      Finder inside(Type type) => find.descendant(
        of: find.byType(control),
        matching: find.byType(type),
      );
      expect(inside(ScaleTransition), findsNothing);
      expect(inside(AnimatedScale), findsNothing);
      for (final transform in tester.widgetList<Transform>(inside(Transform))) {
        expect(transform.transform.getMaxScaleOnAxis(), 1);
      }
    }
    final ink = silentInkIn(tester, find.byType(CardRowInk));
    expect(ink.splashFactory, NoSplash.splashFactory);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.style!.splashFactory, NoSplash.splashFactory);
    await press.up();
  });

  testWidgets('AC-2e: a press that turns into a scroll fades out and does '
      'not tap', (tester) async {
    var taps = 0;
    await pumpComponent(tester, _scrollingRows(() => taps++));
    final row = find.byType(CardRowInk).first;
    final press = await tester.startGesture(tester.getCenter(row));
    await tester.pump(kPressTimeout);
    await tester.pump(AppMotion.quick);
    expect(_fillAlpha(tester, row), AppSurfaceColors.rowPressed.a);

    await press.moveBy(const Offset(0, -_rowHeight));
    await tester.pump();
    await tester.pump(AppMotion.quick);
    expect(_fillAlpha(tester, row), 0);
    await press.up();
    await tester.pumpAndSettle();
    expect(taps, 0);
  });

  testWidgets('AC-2f: releasing outside the control fades out and does not '
      'tap', (tester) async {
    var taps = 0;
    await pumpComponent(tester, _row(() => taps++));
    final row = find.byType(CardRowInk);
    final press = await tester.startGesture(tester.getCenter(row));
    await tester.pump(AppMotion.quick);

    await press.moveTo(tester.getBottomRight(row) + const Offset(0, 200));
    await tester.pump();
    await tester.pump(AppMotion.quick);
    expect(_fillAlpha(tester, row), 0);
    await press.up();
    await tester.pumpAndSettle();
    expect(taps, 0);
  });

  testWidgets('AC-2g: a disabled control shows no fill when pressed', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const Column(
        children: [
          SecondaryActionButton(label: 'Off', onPressed: null),
          AdjustTimeButton(offset: Duration(seconds: 15), onPressed: null),
        ],
      ),
    );
    for (final type in [SecondaryActionButton, AdjustTimeButton]) {
      final control = find.byType(type);
      final press = await tester.startGesture(tester.getCenter(control));
      await tester.pumpAndSettle();
      // A glass control with no tap has no fill at all.
      final hasFill = pressedFillIn(control).evaluate().isNotEmpty;
      if (hasFill) expect(_fillAlpha(tester, control), 0, reason: '$type');
      await press.up();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-2i: a tap fires once with no system sound or haptic', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(tester, _row(() => taps++));
    final calls = recordPlatformCalls(tester);

    await tester.tap(find.byType(CardRowInk));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(calls, isEmpty);
    expect(silentInkIn(tester, find.byType(CardRowInk)).enableFeedback, false);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-5b: with $name a press fill is a cut both ways', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await pumpComponent(tester, _row(() {}));
      final row = find.byType(CardRowInk);

      final press = await tester.startGesture(tester.getCenter(row));
      await tester.pump();
      expect(_fillAlpha(tester, row), AppSurfaceColors.rowPressed.a);
      await press.up();
      await tester.pump();
      expect(_fillAlpha(tester, row), 0);
    });
  }
}
