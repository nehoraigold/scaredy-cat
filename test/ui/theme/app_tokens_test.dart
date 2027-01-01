import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

final _palette = {
  'background': (AppColors.background, const Color(0xFF08060C)),
  'surface': (AppColors.surface, const Color(0xFF190F28)),
  'surfaceHigh': (AppColors.surfaceHigh, const Color(0xFF27173C)),
  'outline': (AppColors.outline, const Color(0xFF2A1D3B)),
  'accentFill': (AppColors.accentFill, const Color(0xFF9042F5)),
  'accent': (AppColors.accent, const Color(0xFFD4B5F7)),
  'nameAccent': (AppColors.nameAccent, const Color(0xFFA865FF)),
  'textPrimary': (AppColors.textPrimary, const Color(0xFFFFFFFF)),
  'textMuted': (AppColors.textMuted, const Color(0xFFB3A6C6)),
  'error': (AppColors.error, const Color(0xFFFF8A8A)),
  'timerDot': (AppColors.timerDot, const Color(0xFFFFC857)),
  'ringTrack': (AppLook.standard.timer.track, const Color(0xFF2A1D3B)),
};

void main() {
  test('#199 AC-1: AppColors holds the Moonlit glass palette', () {
    _palette.forEach((name, pair) {
      final (actual, expected) = pair;

      expect(actual, expected, reason: name);
    });
  });

  test('E-4: every palette color is fully opaque', () {
    _palette.forEach((name, pair) {
      expect(pair.$1.a, 1.0, reason: '$name is translucent');
    });
  });

  test('#202: the timer ring, readout, control and bottom spacing', () {
    expect(AppTimerLayout.timerRing, 350);
    expect(AppTimerLayout.timerRingRadius, 163);
    expect(AppTimerLayout.timerRingStroke, 12);
    expect(AppTimerLayout.timerDotRadius, 10);
    expect(AppTimerLayout.timerReadout, const Size(270, 160));
    expect(AppTimerLayout.timerRingMin, 240);
    expect(AppTimerLayout.playbackControl, 88);
    expect(AppTimerLayout.playbackControlIcon, 40);
    expect(AppTimerLayout.timerBottom, 10);
  });

  test('#486 AC-2: the End movie capsule and the title fade before it', () {
    expect(AppTimerLayout.endMovieMenuWidth, 124);
    expect(AppTimerLayout.menuTitleFade, 28);
  });

  test('AC-5: spacing and sizes are unchanged', () {
    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 16);
    expect(AppSpacing.lg, 24);
    expect(AppSpacing.xl, 32);
    expect(AppSpacing.screenEdge, 20);
    expect(AppSpacing.stackGap, 16);
    expect(AppTimerLayout.statusIcon, 48);
    expect(AppMotion.fade, const Duration(milliseconds: 150));
    expect(AppMotion.screenEnter, const Duration(milliseconds: 350));
    expect(AppMotion.screenExit, const Duration(milliseconds: 250));
  });

  test('AC-16, #200: the floating shadow, outside the shape only, and the '
      'floating bar gap', () {
    expect(AppLook.standard.elevation.glass.shadow, const [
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
}
