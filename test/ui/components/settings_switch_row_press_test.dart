import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../press_look_probe.dart';
import '../pressed_fill_probe.dart';
import 'component_harness.dart';

const _title = 'Example setting';
const _help = 'Muted help text';

final _row = find.byType(SettingsRow);

/// Pumps a switch row fixed at [value] and records every change it reports.
Future<List<bool>> _pumpRow(
  WidgetTester tester, {
  bool value = false,
  String? helpText = _help,
}) async {
  final changes = <bool>[];
  await pumpComponent(
    tester,
    SettingsSwitchRow(
      title: _title,
      helpText: helpText,
      value: value,
      onChanged: changes.add,
    ),
  );
  return changes;
}

void main() {
  for (final value in [false, true]) {
    final state = value ? 'on' : 'off';

    testWidgets('#470 AC-3: a row that is $state looks the same as at rest '
        'when held for 2 s, and its release flips it once', (tester) async {
      final changes = await _pumpRow(tester, value: value);
      final atRest = await paintedPixels(tester, _row);

      final press = await holdAt(tester, tester.getCenter(_row));
      await tester.pump(const Duration(seconds: 2));

      expect(await looksLike(tester, _row, atRest), isTrue);
      expect(changes, isEmpty);
      await release(tester, press);
      expect(changes, [!value]);
    });

    for (final helpText in [_help, null]) {
      testWidgets('#470 AC-10: a row that is $state '
          '${helpText == null ? 'without' : 'with'} help text is one node '
          'whose tap action flips it once', (tester) async {
        final semantics = tester.ensureSemantics();
        final changes = await _pumpRow(
          tester,
          value: value,
          helpText: helpText,
        );

        final node = tester.getSemantics(_row);
        expect(node.label, [_title, ?helpText].join('\n'));
        expect(node.childrenCount, 0);
        expect(
          node,
          isSemantics(
            hasToggledState: true,
            isToggled: value,
            hasTapAction: true,
          ),
        );
        tester.semantics.tap(find.semantics.byLabel(node.label));
        await tester.pumpAndSettle();
        expect(changes, [!value]);
        semantics.dispose();
      });
    }
  }

  testWidgets('#470 AC-11: keyboard focus still paints its highlight, and '
      'Space flips the row once', (tester) async {
    final changes = await _pumpRow(tester);
    final unfocused = await paintedPixels(tester, _row);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(await looksLike(tester, _row, unfocused), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(changes, [true]);
  });

  testWidgets('#470 AC-12: mouse hover still paints its highlight, and '
      'holding the button adds nothing to it', (tester) async {
    await _pumpRow(tester);
    final atRest = await paintedPixels(tester, _row);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: tester.getBottomLeft(_row) + const Offset(0, 100),
    );
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(_row));
    await tester.pumpAndSettle();
    final hovered = await paintedPixels(tester, _row);
    expect(listEquals(hovered, atRest), isFalse);

    await mouse.down(tester.getCenter(_row));
    await tester.pump(kPressTimeout);
    await tester.pumpAndSettle();
    expect(await looksLike(tester, _row, hovered), isTrue);
    await release(tester, mouse);
  });

  testWidgets('#470 AC-9: a plain row with a tap still fills by default', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      SettingsRow(title: _title, trailing: const SizedBox(), onTap: () {}),
    );

    final press = await holdAt(tester, tester.getCenter(_row));

    expect(
      paintedFillColor(tester, pressedFillIn(_row)),
      AppSurfaceColors.rowPressed,
    );
    await release(tester, press);
  });
}
