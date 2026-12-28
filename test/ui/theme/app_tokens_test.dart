import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

const _palette = {
  'background': (AppColors.background, Color(0xFF08060C)),
  'surface': (AppColors.surface, Color(0xFF190F28)),
  'surfaceHigh': (AppColors.surfaceHigh, Color(0xFF27173C)),
  'outline': (AppColors.outline, Color(0xFF2A1D3B)),
  'accentFill': (AppColors.accentFill, Color(0xFF9042F5)),
  'accent': (AppColors.accent, Color(0xFFD4B5F7)),
  'nameAccent': (AppColors.nameAccent, Color(0xFFA865FF)),
  'textPrimary': (AppColors.textPrimary, Color(0xFFFFFFFF)),
  'textMuted': (AppColors.textMuted, Color(0xFFB3A6C6)),
  'error': (AppColors.error, Color(0xFFFF8A8A)),
  'timerDot': (AppColors.timerDot, Color(0xFFFFC857)),
  'ringTrack': (AppColors.ringTrack, Color(0xFF2A1D3B)),
};

void main() {
  test('#199 AC-1: AppColors holds the Moonlit glass palette', () {
    _palette.forEach((name, pair) {
      final (actual, expected) = pair;

      expect(actual, expected, reason: name);
    });
  });

  test('#199 AC-1: onAccent is gone, because text on violet is white', () {
    final colors = File('lib/ui/theme/app_colors.dart').readAsStringSync();

    expect(colors, isNot(contains('onAccent')));
  });

  test('E-4: every palette color is fully opaque', () {
    _palette.forEach((name, pair) {
      expect(pair.$1.a, 1.0, reason: '$name is translucent');
    });
  });

  test('#202: the timer ring, readout, control and bottom spacing', () {
    expect(AppSizes.timerRing, 350);
    expect(AppSizes.timerRingRadius, 163);
    expect(AppSizes.timerRingStroke, 12);
    expect(AppSizes.timerDotRadius, 10);
    expect(AppSizes.timerReadout, const Size(270, 160));
    expect(AppSizes.timerRingMin, 240);
    expect(AppSizes.playbackControl, 88);
    expect(AppSizes.playbackControlIcon, 40);
    expect(AppSpacing.timerBottom, 10);
  });

  test('AC-5: the card radius is 16, spacing and sizes are unchanged', () {
    expect(AppRadius.card, 16);
    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 16);
    expect(AppSpacing.lg, 24);
    expect(AppSpacing.xl, 32);
    expect(AppSpacing.screenEdge, 20);
    expect(AppSpacing.stackGap, 16);
    expect(AppSizes.statusIcon, 48);
    expect(AppMotion.fade, const Duration(milliseconds: 150));
    expect(AppMotion.screenEnter, const Duration(milliseconds: 350));
    expect(AppMotion.screenExit, const Duration(milliseconds: 250));
  });

  test('AC-16, #200: the floating shadow, outside the shape only, and the '
      'floating bar gap', () {
    expect(AppElevation.glass.shadow, const [
      BoxShadow(
        color: AppColors.shadow,
        blurRadius: 23.4,
        offset: Offset(0, 10),
        blurStyle: BlurStyle.outer,
      ),
    ]);
    expect(AppColors.shadow, const Color(0x73000000));
    expect(AppSpacing.floatingBarGap, 12);
    expect(AppTheme.build().colorScheme.shadow.a, 0);
  });

  test('AC-9: the shadow and seed-era color tokens are gone', () {
    final colors = File('lib/ui/theme/app_colors.dart').readAsStringSync();

    expect(File('lib/ui/theme/app_shadows.dart').existsSync(), isFalse);
    for (final removed in ['seed', 'playToggle', 'timerShadow']) {
      expect(colors, isNot(contains(removed)), reason: removed);
    }
  });
}
