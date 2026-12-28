import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_about_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

void _expectStyle(
  TextStyle style, {
  required double size,
  required double height,
}) {
  expect(style.fontSize, size);
  expect(style.height, height);
  expect(style.fontWeight, FontWeight.w400);
  expect(style.letterSpacing, 0);
}

void main() {
  test('#204 AC-19: the About colors are the mockup values', () {
    expect(AppSurfaceColors.aboutBody, const Color(0xFFE6DDF0));
    expect(
      AppTheme.build().colorScheme.onSurfaceVariant,
      const Color(0xFFB3A6C6),
    );
  });

  test('#204 AC-19: the body and build info are the mockup type', () {
    _expectStyle(AppAboutTypography.body, size: 19, height: 1.5);
    _expectStyle(AppAboutTypography.buildInfo, size: 14, height: 1.55);
    expect(AppAboutTypography.body.fontFeatures, isNull);
    expect(AppAboutTypography.buildInfo.fontFeatures, const [
      FontFeature.tabularFigures(),
    ]);
  });

  test('#204 AC-19: the About spacing and cat size are the mockup values', () {
    expect(AppSpacing.aboutCatTop, 12);
    expect(AppSpacing.aboutTitleTop, 16);
    expect(AppSpacing.aboutTitleBottom, 14);
    expect(AppSpacing.aboutBuildInfoTop, AppSpacing.xl);
    expect(AppSpacing.xl, 32);
    expect(AppSizes.logoHero, 152);
  });
}
