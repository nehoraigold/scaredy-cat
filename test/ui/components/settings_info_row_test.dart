import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/settings/settings_info_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../press_look_probe.dart';
import 'component_harness.dart';

const _title = 'Version';
const _value = '0.0.1 (1)';
const _longHost =
    'a-very-long-backend-host-name-for-testing.region-one.example.com';

Future<void> _pumpRow(
  WidgetTester tester, {
  String value = _value,
  double textScale = 1,
}) => pumpComponent(
  tester,
  SettingsInfoRow(title: _title, value: value),
  textScale: textScale,
);

final _row = find.byType(SettingsInfoRow);

void main() {
  testWidgets('AC-22: tapping or long-pressing does nothing, with no ink', (
    tester,
  ) async {
    await _pumpRow(tester);

    expect(
      find.descendant(of: _row, matching: find.byType(CardRowInk)),
      findsNothing,
    );
    expect(
      find.descendant(of: _row, matching: find.byType(InkWell)),
      findsNothing,
    );
    expect(
      find.descendant(of: _row, matching: find.byType(GestureDetector)),
      findsNothing,
    );
    await tester.tap(_row, warnIfMissed: false);
    await tester.longPress(_row, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('#470 AC-13: a held row looks the same as at rest and has no tap '
      'action', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester);
    final atRest = await paintedPixels(tester, _row);

    final press = await holdAt(tester, tester.getCenter(_row));

    expect(await looksLike(tester, _row, atRest), isTrue);
    expect(tester.getSemantics(_row), isSemantics(hasTapAction: false));
    await release(tester, press);
    semantics.dispose();
  });

  testWidgets('AC-23: one node reads the title then the value, not a button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester);

    final node = tester.getSemantics(_row);
    expect(node.label, '$_title\n$_value');
    expect(node, isSemantics(isButton: false, hasTapAction: false));
    expect(
      node,
      isNot(isSemantics(hasLongPressAction: true)),
      reason: 'no long-press copy',
    );
    expect(tester.getSemantics(find.text(_value)), same(node));
    semantics.dispose();
  });

  testWidgets('the value is end-aligned in the muted help style', (
    tester,
  ) async {
    await _pumpRow(tester);
    final colors = appTheme(tester, _row).colorScheme;

    final value = tester.widget<Text>(find.text(_value));
    expect(value.textAlign, TextAlign.end);
    expect(value.style?.fontSize, AppContentTypography.settingHelp.fontSize);
    expect(value.style?.color, colors.onSurfaceVariant);
    final row = tester.getRect(_row);
    expect(
      tester.getRect(find.text(_value)).right,
      moreOrLessEquals(row.right - AppSpacing.settingRowSide),
    );
  });

  testWidgets('AC-24: a SettingsRow with no onTap has no ink or tap action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const SettingsRow(title: _title, trailing: SizedBox(), onTap: null),
    );

    expect(find.byType(CardRowInk), findsNothing);
    expect(
      tester.getSemantics(find.byType(SettingsRow)),
      isSemantics(hasTapAction: false),
    );
    semantics.dispose();
  });

  testWidgets('AC-24: a SettingsRow with onTap still inks and taps', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      SettingsRow(
        title: _title,
        trailing: const SizedBox(),
        onTap: () => taps++,
      ),
    );

    expect(find.byType(CardRowInk), findsOneWidget);
    await tester.tap(find.byType(SettingsRow));
    expect(taps, 1);
  });

  testWidgets(
    'AC-25: a long value at 2x wraps within half the row, untrimmed',
    (tester) async {
      await _pumpRow(tester, value: _longHost, textScale: 2);

      expect(tester.takeException(), isNull);
      final row = tester.getRect(_row);
      final value = tester.getRect(find.text(_longHost));
      final free =
          row.width - 2 * AppSpacing.settingRowSide - AppSpacing.settingRowGap;
      expect(value.width, lessThanOrEqualTo(free / 2 + 0.01));
      expect(value.height, greaterThan(2 * 2 * 16), reason: 'several lines');
      expect(row.height, greaterThan(AppSizes.settingRowHeight));
      final text = tester.widget<Text>(find.text(_longHost));
      expect(text.overflow, isNot(TextOverflow.ellipsis));
      expect(text.maxLines, isNull);
    },
  );
}
