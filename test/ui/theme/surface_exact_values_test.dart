import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// `#RRGGBB` at [opacity], rounded the way a browser stores it.
Color _css(int rgb, double opacity) =>
    Color((opacity * 255).round() << 24 | rgb);

/// Flutter's blur radius for a CSS blur, so both draw the same sigma.
double _blurRadius(double cssBlur) => (cssBlur / 2 - 0.5) / 0.57735;

void _expectShadow(
  List<BoxShadow> shadow, {
  required Offset offset,
  required double cssBlur,
  required Color color,
}) {
  final only = shadow.single;
  expect(only.offset, offset);
  expect(only.blurRadius, closeTo(_blurRadius(cssBlur), 0.05));
  expect(only.color, color);
  expect(only.spreadRadius, 0);
  expect(only.blurStyle, BlurStyle.outer);
}

void main() {
  test('#217 AC-4: the card, button and glass depths are the mockup '
      'shadows and highlights', () {
    _expectShadow(
      AppLook.standard.elevation.card.shadow,
      offset: const Offset(0, 16),
      cssBlur: 36,
      color: _css(0x000000, 0.35),
    );
    expect(AppLook.standard.elevation.card.highlight, _css(0xEBDBF9, 0.10));
    _expectShadow(
      AppLook.standard.elevation.button.shadow,
      offset: const Offset(0, 10),
      cssBlur: 24,
      color: _css(0x000000, 0.45),
    );
    expect(AppLook.standard.elevation.button.highlight, _css(0xEBDBF9, 0.35));
    _expectShadow(
      AppLook.standard.elevation.glass.shadow,
      offset: const Offset(0, 10),
      cssBlur: 28,
      color: _css(0x000000, 0.45),
    );
    expect(AppLook.standard.elevation.glass.highlight, _css(0xFFFFFF, 0.20));
    expect(AppElevation.highlightOffset, const Offset(0, 1));
  });

  test('#217 AC-4: the card and button gradients are the mockup stops', () {
    expect((AppLook.standard.gradients.card as LinearGradient).colors, const [
      Color(0xFF27173C),
      Color(0xFF190F28),
    ]);
    expect(
      (AppLook.standard.gradients.primaryButton as LinearGradient).colors,
      const [Color(0xFF9042F5), Color(0xFF6F27D7)],
    );
  });

  test('#217 AC-4: the surface colors are the mockup values', () {
    expect(AppLook.standard.surface.hairline, _css(0xEBDBF9, 0.09));
    expect(AppLook.standard.surface.secondaryFill, _css(0xD4B5F7, 0.09));
    expect(AppLook.standard.surface.secondaryEdge, _css(0xD4B5F7, 0.28));
    expect(AppSurfaceColors.raisedButtonFill.a, 0);
    expect(AppColors.cardShadow, _css(0x000000, 0.35));
  });

  test('#217 AC-4: the radii, sizes and spacing are the mockup values', () {
    expect(AppRadius.raisedCard, 26);
    expect(AppSizes.backButton, 48);
    expect(AppSizes.actionButton, 58);
    expect(AppSizes.buttonIcon, 20);
    expect(AppSizes.hairline, 1);
    expect(AppSpacing.headerGap, 14);
    expect(AppSpacing.titleVertical, 7);
    expect(AppSpacing.detailTop, 2);
    expect(AppSpacing.buttonIconGap, 10);
  });

  test('#217 AC-4: the detail line and button label are the mockup type', () {
    const detail = AppContentTypography.detailLine;
    expect(detail.fontSize, 16);
    expect(detail.fontWeight, FontWeight.w400);
    expect(detail.height, 1.45);
    expect(detail.fontFamily, isNull, reason: 'the system font');
    const button = AppContentTypography.button;
    expect(button.fontSize, 18);
    expect(button.fontWeight, FontWeight.w700);
    expect(button.letterSpacing, 0);
    expect(button.height! * 18, closeTo(21, 1e-9));
    expect(button.fontFamily, isNull, reason: 'the system font');
    expect(detail.color, isNull);
    expect(button.color, isNull);
  });
}
