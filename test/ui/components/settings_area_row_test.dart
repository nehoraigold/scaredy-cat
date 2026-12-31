import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_tile.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

const _title = 'Warnings';
const _summary = '3 s before · All scares';

Future<void> _pumpRow(
  WidgetTester tester, {
  String title = _title,
  String? summary = _summary,
  VoidCallback? onTap,
  double textScale = 1,
}) => pumpComponent(
  tester,
  Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: SettingsAreaRow(
      glyph: AppGlyph.vibrate,
      title: title,
      summary: summary,
      onTap: onTap ?? () {},
    ),
  ),
  textScale: textScale,
);

Finder get _texts => find.descendant(
  of: find.byType(SettingsAreaRow),
  matching: find.byType(Text),
);

void main() {
  testWidgets('AC-1: the glyph on its tile, the title, then the chevron', (
    tester,
  ) async {
    await _pumpRow(tester);
    final colors = appTheme(tester, find.byType(SettingsAreaRow)).colorScheme;

    final tile = tester.getRect(find.byType(GlyphTile));
    final title = tester.getRect(find.text(_title));
    final chevron = tester.getRect(findGlyph(AppGlyph.rowChevron));
    expect(tile.size, const Size.square(40));
    expect(tile.right, lessThan(title.left));
    expect(title.right, lessThan(chevron.left));
    final glyph = tester.widget<GlyphIcon>(findGlyph(AppGlyph.vibrate));
    expect(glyph.color, colors.secondary);
    expect(glyph.size, const Size.square(24));
    expect(
      tester.widget<GlyphIcon>(findGlyph(AppGlyph.rowChevron)).color,
      AppSurfaceColors.chevron,
    );
  });

  testWidgets('AC-1: 18 at the sides, 14 between the parts and 12 above and '
      'below', (tester) async {
    await _pumpRow(tester, textScale: 2);

    final row = tester.getRect(find.byType(SettingsAreaRow));
    final tile = tester.getRect(find.byType(GlyphTile));
    final text = tester.getRect(
      find.descendant(
        of: find.byType(SettingsAreaRow),
        matching: find.byType(Expanded),
      ),
    );
    final chevron = tester.getRect(findGlyph(AppGlyph.rowChevron));
    expect(tile.left - row.left, 18);
    expect(row.right - chevron.right, 18);
    expect(text.left - tile.right, 14);
    expect(chevron.left - text.right, 14);
    expect(tester.getTopLeft(find.text(_title)).dy - row.top, 12);
    expect(row.bottom - tester.getBottomLeft(find.text(_summary)).dy, 12);
  });

  testWidgets('AC-2: the summary is the second line, 15/w400 '
      'onSurfaceVariant, 3 below the 17/w600 title', (tester) async {
    await _pumpRow(tester);
    final colors = appTheme(tester, find.byType(SettingsAreaRow)).colorScheme;

    expect(
      tester.widget<Text>(find.text(_title)).style,
      AppContentTypography.settingTitle.copyWith(color: colors.onSurface),
    );
    expect(
      tester.widget<Text>(find.text(_summary)).style,
      AppContentTypography.settingHelp.copyWith(color: colors.onSurfaceVariant),
    );
    expect(
      tester.getTopLeft(find.text(_summary)).dy -
          tester.getBottomLeft(find.text(_title)).dy,
      3,
    );
  });

  testWidgets('AC-2, E-5: a null or empty summary shows no second line', (
    tester,
  ) async {
    await _pumpRow(tester, summary: null);
    expect(_texts, findsOneWidget);

    await _pumpRow(tester, summary: '');
    expect(_texts, findsOneWidget);
  });

  testWidgets('AC-4: one button node that reads the title, then the summary', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester);
    expect(
      tester.getSemantics(find.byType(SettingsAreaRow)),
      matchesSemantics(
        label: 'Warnings, 3 s before · All scares',
        isButton: true,
        hasTapAction: true,
      ),
    );

    await _pumpRow(tester, summary: null);
    expect(
      tester.getSemantics(find.byType(SettingsAreaRow)),
      matchesSemantics(label: _title, isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-4: the glyph, the chevron and the texts add no nodes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester);

    final row = tester.getSemantics(find.byType(SettingsAreaRow));
    expect(row.childrenCount, 0);
    semantics.dispose();
  });

  testWidgets('a tap anywhere on the row calls onTap once', (tester) async {
    var taps = 0;
    await _pumpRow(tester, onTap: () => taps++);

    await tester.tap(find.byType(GlyphTile));
    await tester.tap(findGlyph(AppGlyph.rowChevron));

    expect(taps, 2);
  });

  testWidgets('E-4: a long title and summary wrap at 2x text without '
      'overflow', (tester) async {
    await _pumpRow(
      tester,
      // The test font draws every glyph 1 em wide, so these already wrap.
      title: 'Long area title wraps',
      summary: 'Long summary · More',
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final chevron = tester.getRect(findGlyph(AppGlyph.rowChevron));
    expect(chevron.right, lessThanOrEqualTo(phoneWidth));
    expect(
      tester.getSize(find.byType(SettingsAreaRow)).height,
      greaterThan(78),
    );
  });
}
