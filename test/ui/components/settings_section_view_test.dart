import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/settings_row.dart';
import 'package:scaredy_cat/ui/components/settings_section_view.dart';
import 'package:scaredy_cat/ui/components/settings_switch.dart';
import 'package:scaredy_cat/ui/components/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../pressed_fill_probe.dart';
import 'component_harness.dart';

const _help = 'Help text';

SettingsSwitchRow _switchRow(int number, {String? helpText}) =>
    SettingsSwitchRow(
      title: 'Row $number',
      helpText: helpText,
      value: number.isOdd,
      onChanged: (_) {},
    );

Future<void> _pumpSection(
  WidgetTester tester,
  List<Widget> rows, {
  double textScale = 1.0,
}) => pumpComponent(
  tester,
  Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: SettingsSectionView(title: 'Section', rows: rows),
  ),
  textScale: textScale,
);

Finder _hairlines() => find.byWidgetPredicate(
  (widget) => widget is ColoredBox && widget.color == AppSurfaceColors.hairline,
);

double _rowHeight(WidgetTester tester, int number) =>
    tester.getSize(find.widgetWithText(SettingsRow, 'Row $number')).height;

void main() {
  testWidgets('AC-3: three rows share one card with two full-width hairlines', (
    tester,
  ) async {
    await _pumpSection(tester, [for (var i = 1; i <= 3; i++) _switchRow(i)]);

    expect(find.byType(DividedCard), findsOneWidget);
    expect(find.byType(AppCard), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    final card = tester.getSize(find.byType(DividedCard));
    final lines = tester.renderObjectList<RenderBox>(_hairlines()).toList();
    expect(lines, hasLength(2));
    for (final line in lines) {
      expect(line.size, Size(card.width, 1));
    }
  });

  testWidgets('AC-3: a row draws no card fill, border or shape of its own', (
    tester,
  ) async {
    await _pumpSection(tester, [_switchRow(1)]);

    final boxes = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(SettingsRow),
        matching: find.byType(DecoratedBox),
      ),
    );
    bool isInside(DecoratedBox box, Type type) => find
        .ancestor(of: find.byWidget(box), matching: find.byType(type))
        .evaluate()
        .isNotEmpty;
    final ownDecoration = boxes.where(
      (box) => !isInside(box, SettingsSwitch) && !isInside(box, PressedFill),
    );
    expect(ownDecoration, isEmpty);
    // The pressed fill paints nothing at rest.
    final fill = pressedFillIn(find.byType(SettingsRow));
    expect(paintedFillColor(tester, fill).a, 0);
  });

  testWidgets('AC-4: the first row is 78 and a row after a line is 77 plus '
      'the line', (tester) async {
    await _pumpSection(tester, [_switchRow(1), _switchRow(2)]);

    expect(_rowHeight(tester, 1), 78);
    expect(_rowHeight(tester, 2), 77);
    final card = tester.getSize(find.byType(DividedCard)).height;
    expect(card, 78 + 1 + 77);
  });

  testWidgets('AC-4: 12 above and below, 18 at the sides and 14 before the '
      'switch', (tester) async {
    // At 2x the text is taller than 78 - 24, so the padding sets the height.
    await _pumpSection(tester, [_switchRow(1, helpText: _help)], textScale: 2);

    final row = tester.getRect(find.byType(SettingsRow));
    final title = tester.getRect(find.text('Row 1'));
    final help = tester.getRect(find.text(_help));
    final text = tester.getRect(
      find.descendant(
        of: find.byType(SettingsRow),
        matching: find.byType(Expanded),
      ),
    );
    final toggle = tester.getRect(find.byType(SettingsSwitch));
    expect(row.height, greaterThan(78));
    expect(title.top - row.top, 12);
    expect(row.bottom - help.bottom, 12);
    expect(title.left - row.left, 18);
    expect(row.right - toggle.right, 18);
    expect(toggle.left - text.right, 14);
  });

  testWidgets('AC-5: the title is 17/w600 onSurface, the help 15/w400 '
      'onSurfaceVariant, 3 apart', (tester) async {
    await _pumpSection(tester, [_switchRow(1, helpText: _help)]);
    final colors = appTheme(tester, find.byType(SettingsRow)).colorScheme;

    final title = tester.widget<Text>(find.text('Row 1')).style!;
    final help = tester.widget<Text>(find.text(_help)).style!;
    expect(
      title,
      AppContentTypography.settingTitle.copyWith(color: colors.onSurface),
    );
    expect([title.fontSize, title.fontWeight], [17, FontWeight.w600]);
    expect(
      help,
      AppContentTypography.settingHelp.copyWith(color: colors.onSurfaceVariant),
    );
    expect([help.fontSize, help.fontWeight], [15, FontWeight.w400]);
    expect(
      tester.getTopLeft(find.text(_help)).dy -
          tester.getBottomLeft(find.text('Row 1')).dy,
      3,
    );
  });

  testWidgets('AC-5: a row with no help text has only its title', (
    tester,
  ) async {
    await _pumpSection(tester, [_switchRow(1)]);

    final texts = find.descendant(
      of: find.byType(SettingsRow),
      matching: find.byType(Text),
    );
    expect(texts, findsOneWidget);
  });

  testWidgets('#247 E-11: with no title, no heading text or header node, '
      'only 26 above the card', (tester) async {
    await pumpComponent(tester, SettingsSectionView(rows: [_switchRow(1)]));

    expect(find.byType(SectionHeading), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.header == true,
      ),
      findsNothing,
    );
    final section = tester.getRect(find.byType(SettingsSectionView));
    expect(tester.getTopLeft(find.byType(DividedCard)).dy - section.top, 26);
  });

  testWidgets('E-3: a single row has no line and is 78 high', (tester) async {
    await _pumpSection(tester, [_switchRow(1)]);

    expect(_hairlines(), findsNothing);
    expect(tester.getSize(find.byType(DividedCard)).height, 78);
  });
}
