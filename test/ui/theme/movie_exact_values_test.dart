import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sheet_layout.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// `#RRGGBB` at [opacity], rounded the way a browser stores it.
Color _css(int rgb, double opacity) =>
    Color((opacity * 255).round() << 24 | rgb);

void _expectStyle(TextStyle style, double size, FontWeight weight) {
  expect(style.fontSize, size);
  expect(style.fontWeight, weight);
  expect(style.height, isNotNull, reason: 'never Material 1.43');
  expect(style.color, isNull);
}

void main() {
  test('#201: the sheet colors, gradient, depth and radius are the mockup '
      'values', () {
    expect(AppSurfaceColors.scrim, _css(0x040208, 0.66));
    expect(AppSurfaceColors.sheetBody, const Color(0xFFCFC3DF));
    expect(AppGradients.sheet.colors, const [
      Color(0xFF321D4D),
      Color(0xFF1D1130),
    ]);
    final shadow = AppElevation.sheet.shadow.single;
    expect(shadow.offset, const Offset(0, -10));
    expect(shadow.blurRadius, 33.8);
    expect(shadow.color, _css(0x000000, 0.5));
    expect(shadow.blurStyle, BlurStyle.outer);
    expect(AppElevation.sheet.highlight, _css(0xEBDBF9, 0.18));
    expect(AppRadius.sheet, 38);
  });

  test('#201: the Movie and sheet sizes and spacing are the mockup values', () {
    expect(AppSizes.scareRowHeight, 62);
    expect(AppSizes.scareIcon, 24);
    expect(AppSizes.expandIcon, 20);
    expect(AppSpacing.headerBottom, 22);
    expect(AppSpacing.hintTop, 12);
    expect(AppSpacing.hintInset, 24);
    expect(AppSpacing.statVertical, 16);
    expect(AppSpacing.statGap, 2);
    expect(AppSpacing.scareRowGap, 14);
    expect(AppSheetLayout.sheetEdge, 8);
    expect(AppSheetLayout.sheetTop, 28);
    expect(AppSheetLayout.sheetSide, 20);
    expect(AppSheetLayout.sheetBottom, 24);
    expect(AppSheetLayout.sheetGap, 14);
    expect(AppSheetLayout.sheetTextInset, 4);
    expect(AppSheetLayout.sheetBodyBottom, 8);
  });

  test('#201: the Movie and sheet type are the mockup values', () {
    _expectStyle(AppContentTypography.scareLead, 18, FontWeight.w600);
    expect(AppContentTypography.scareLead.fontFeatures, isNull);
    _expectStyle(AppContentTypography.scareMeta, 16, FontWeight.w400);
    expect(AppContentTypography.scareMeta.fontFeatures, const [
      FontFeature.tabularFigures(),
    ]);
    _expectStyle(AppContentTypography.statLabel, 15, FontWeight.w400);
    _expectStyle(AppContentTypography.hint, 15, FontWeight.w400);
    expect(AppContentTypography.hint.height, 1.4);
    _expectStyle(AppContentTypography.sheetBody, 17, FontWeight.w400);
    expect(AppContentTypography.sheetBody.height, 1.45);
    _expectStyle(AppTypography.statNumber, 32, FontWeight.w700);
    expect(AppTypography.statNumber.height, 1.1);
    _expectStyle(AppTypography.sheetHeading, 25, FontWeight.w700);
    expect(AppTypography.sheetHeading.letterSpacing, -0.4);
    for (final style in [
      AppTypography.statNumber,
      AppTypography.sheetHeading,
    ]) {
      expect(style.fontFamily, AppTypography.displayFamily);
    }
  });

  test('AC-7: expand, collapse and scareWarning are the mockup paths on a '
      '24 view box, with their strokes', () {
    final expected = {
      AppGlyph.expand: (2.4, const Rect.fromLTRB(6, 9.5, 18, 15.5)),
      AppGlyph.collapse: (2.4, const Rect.fromLTRB(6, 8.5, 18, 14.5)),
      AppGlyph.scareWarning: (1.9, const Rect.fromLTRB(3.5, 4.5, 20.5, 19)),
    };
    for (final MapEntry(key: glyph, value: (stroke, bounds))
        in expected.entries) {
      expect(glyph.viewBox, const Size.square(24), reason: '$glyph');
      expect(glyph.strokeWidth, stroke, reason: '$glyph');
      expect(glyph.path.getBounds(), bounds, reason: '$glyph');
    }
    final warning = AppGlyph.scareWarning.path;
    expect(warning.contains(const Offset(12, 12)), isTrue);
  });
}
