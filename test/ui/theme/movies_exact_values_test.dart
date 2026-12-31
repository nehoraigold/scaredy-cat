import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_no_movies_layout.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import '../components/component_harness.dart';

/// `#RRGGBB` at [opacity], rounded the way a browser stores it.
Color _css(int rgb, double opacity) =>
    Color((opacity * 255).round() << 24 | rgb);

void main() {
  test('#218: the Movies colors are the mockup values', () {
    expect(AppSurfaceColors.chevron, const Color(0xFF9A8BB0));
    expect(AppSurfaceColors.rowPressed, _css(0xD4B5F7, 0.17));
  });

  test('#218: the Movies sizes and spacing are the mockup values', () {
    expect(AppSizes.logoStatus, 128);
    expect(AppSizes.movieRowMinHeight, 70);
    expect(AppSizes.rowChevron, const Size(9, 15));
    expect(AppSpacing.headerTop, 13);
    expect(AppSpacing.logoGap, 10);
    expect(AppSpacing.headingTop, 26);
    expect(AppSpacing.headingBottom, 12);
    expect(AppSpacing.headingInset, 4);
    expect(AppSpacing.rowStart, 18);
    expect(AppSpacing.rowEnd, 16);
    expect(AppSpacing.rowGap, 12);
    expect(AppSpacing.rowTextGap, 3);
    expect(AppNoMoviesLayout.top, 110);
    expect(AppNoMoviesLayout.topKeyboardUp, 24);
    expect(AppSpacing.statusGap, 16);
    expect(AppSpacing.statusDetailGap, 8);
  });

  test('#467 AC-12: a Movies row keeps 14 dp above and below its text', () {
    expect(AppSpacing.rowVertical, 14);
  });

  test('#218: the row and status type are the mockup values', () {
    void expectStyle(TextStyle style, double size, FontWeight weight) {
      expect(style.fontSize, size);
      expect(style.fontWeight, weight);
      expect(style.height, isNotNull, reason: 'never Material 1.43');
      expect(style.color, isNull);
    }

    expectStyle(AppContentTypography.rowTitle, 17, FontWeight.w600);
    expect(AppContentTypography.rowTitle.letterSpacing, -0.2);
    expectStyle(AppContentTypography.rowDetail, 15, FontWeight.w400);
    expectStyle(AppContentTypography.statusDetail, 17, FontWeight.w400);
    expectStyle(AppTypography.statusTitle, 24, FontWeight.w600);
    expect(AppTypography.statusTitle.fontFamily, AppTypography.displayFamily);
    expect(AppTypography.textTheme.titleMedium!.height, 1.2);
  });

  test('AC-7: rowChevron is the mockup path on a 9×15 view box', () {
    const glyph = AppGlyph.rowChevron;
    expect(glyph.viewBox, const Size(9, 15));
    expect(glyph.strokeWidth, 2.2);
    final bounds = glyph.path.getBounds();
    expect(bounds, const Rect.fromLTRB(1.5, 1.5, 7.5, 13.5));
  });

  testWidgets('AC-5: the app name renders "Cat" in tertiary, 10 dp after '
      'the cat', (tester) async {
    await pumpComponent(tester, const AppHeader());

    final name = tester.widget<RichText>(
      find.descendant(
        of: find.byType(AppHeader),
        matching: find.byType(RichText),
      ),
    );
    TextSpan? accent;
    name.text.visitChildren((span) {
      if (span is TextSpan && span.text == appNameAccent) accent = span;
      return accent == null;
    });
    expect(accent!.style!.color, AppColorScheme.dark.tertiary);
    expect(AppColorScheme.dark.tertiary, const Color(0xFFA865FF));
    expect(
      tester.getTopLeft(find.byType(RichText)).dx -
          tester.getTopRight(find.byType(ScaredyCatLogo)).dx,
      AppSpacing.logoGap,
    );
  });
}
