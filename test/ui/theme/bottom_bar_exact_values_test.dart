import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// `#RRGGBB` at [opacity], rounded the way a browser stores it.
Color _css(int rgb, double opacity) =>
    Color((opacity * 255).round() << 24 | rgb);

void main() {
  test('#200: the glass tints and edges are the mockup values', () {
    expect(GlassTint.plain.gradientIn(AppLook.standard).colors, [
      _css(0x5C308E, 0.52),
      _css(0x201133, 0.66),
    ]);
    expect(GlassTint.accent.gradientIn(AppLook.standard).colors, [
      _css(0x8038E4, 0.52),
      _css(0x4A1C8E, 0.68),
    ]);
    expect(
      GlassTint.plain.edgeIn(AppLook.standard).color,
      _css(0xFFFFFF, 0.14),
    );
    expect(
      GlassTint.accent.edgeIn(AppLook.standard).color,
      _css(0xD4B5F7, 0.34),
    );
    expect(GlassTint.plain.edgeIn(AppLook.standard).width, 1);
    expect(AppLook.standard.elevation.glass.highlight, _css(0xFFFFFF, 0.20));
    expect(AppElevation.glassBlurSigma, 20);
    expect(AppElevation.glassSaturation, 1.8);
    expect(
      AppLook.standard.elevation.glass.shadow.single.color,
      _css(0x000000, 0.45),
    );
  });

  test('#200: the tab bar, buttons and search field are the mockup values', () {
    expect(AppSizes.dock, 64);
    expect(AppRadius.tabPill, 28);
    expect(AppSpacing.tabBarPadding, 4);
    expect(AppSpacing.tabIconGap, 2);
    expect(AppSizes.dockIcon, 24);
    expect(AppSpacing.dockEdge, 16);
    expect(AppSpacing.dockGap, 10);
    expect(AppLook.standard.glass.tabPill, _css(0xD4B5F7, 0.17));
    expect(AppLook.standard.glass.tabSelected, _css(0xE3CCFB, 1));
    expect(AppLook.standard.glass.tabUnselected, _css(0xEBE4F2, 1));
    expect(AppSpacing.searchFieldPadding, 20);
    expect(AppSpacing.searchFieldGap, 12);
  });

  test('#200: the now-playing bar is the mockup values', () {
    expect(AppNowPlayingLayout.nowPlayingBarHeight, 58);
    // #252: the toggle's 48 dp box supplies 6 of the mockup's 12 on each
    // side of the ring.
    const toggleMargin =
        (AppNowPlayingLayout.nowPlayingToggle -
            AppNowPlayingLayout.nowPlayingRing) /
        2;
    expect(AppNowPlayingLayout.nowPlayingStart, 6);
    expect(AppNowPlayingLayout.nowPlayingStart + toggleMargin, 12);
    expect(AppNowPlayingLayout.nowPlayingEnd, 20);
    expect(AppNowPlayingLayout.nowPlayingVertical, 6);
    expect(AppNowPlayingLayout.nowPlayingGap, 6);
    expect(AppNowPlayingLayout.nowPlayingGap + toggleMargin, 12);
    expect(AppNowPlayingLayout.nowPlayingToggle, 48);
    expect(AppNowPlayingLayout.nowPlayingToggleIcon, 20);
    expect(AppNowPlayingLayout.nowPlayingLabelGap, 1);
    expect(AppNowPlayingLayout.nowPlayingRing, 36);
    expect(AppNowPlayingLayout.nowPlayingRingRadius, 15);
    expect(AppNowPlayingLayout.nowPlayingRingStroke, 4);
    expect(AppLook.standard.glass.onAccentMuted, _css(0xEBDBF9, 1));
    expect(AppLook.standard.glass.ringTrack, _css(0xEBDBF9, 0.24));
  });

  test('#200: the text on the bars is the mockup type', () {
    void expectStyle(
      TextStyle style,
      double size,
      FontWeight weight, {
      double? lineHeight,
    }) {
      expect(style.fontSize, size);
      expect(style.fontWeight, weight);
      expect(style.letterSpacing, 0);
      if (lineHeight != null) {
        expect(style.height! * size, closeTo(lineHeight, 1e-9));
      }
    }

    expectStyle(
      AppGlassTypography.tabLabel,
      12,
      FontWeight.w500,
      lineHeight: 15,
    );
    expectStyle(
      AppGlassTypography.tabLabelSelected,
      12,
      FontWeight.w700,
      lineHeight: 15,
    );
    expectStyle(
      AppGlassTypography.nowPlayingLabel,
      13,
      FontWeight.w400,
      lineHeight: 16,
    );
    expectStyle(
      AppGlassTypography.nowPlayingTitle,
      16,
      FontWeight.w600,
      lineHeight: 18,
    );
    expectStyle(
      AppGlassTypography.searchInput,
      18,
      FontWeight.w400,
      lineHeight: 21,
    );
    expectStyle(AppTypography.countdownCompact, 26, FontWeight.w700);
  });

  test('#200, #217 AC-7, #108: the glyphs have the mockup strokes, and '
      'Movies, Play and the major scare are filled', () {
    expect(
      {for (final glyph in AppGlyph.values) glyph: glyph.strokeWidth},
      {
        AppGlyph.movies: null,
        AppGlyph.settings: 1.9,
        AppGlyph.about: 1.9,
        AppGlyph.search: 2.2,
        AppGlyph.close: 2.2,
        AppGlyph.back: 2.4,
        AppGlyph.more: null,
        AppGlyph.play: null,
        AppGlyph.pause: null,
        AppGlyph.checkCircle: 1.8,
        AppGlyph.rowChevron: 2.2,
        AppGlyph.expand: 2.4,
        AppGlyph.collapse: 2.4,
        AppGlyph.scareWarning: 1.9,
        AppGlyph.scareWarningMajor: null,
        AppGlyph.bell: 1.8,
        AppGlyph.vibrate: 2,
        AppGlyph.gear: 1.9,
        AppGlyph.moon: 1.9,
        AppGlyph.wrench: 1.9,
        AppGlyph.help: 1.9,
        AppGlyph.refresh: 2.2,
        AppGlyph.sortFilter: 2.2,
        AppGlyph.check: 2.4,
        AppGlyph.skipBack: 4,
        AppGlyph.skipForward: 4,
      },
    );
    for (final glyph in AppGlyph.values) {
      final viewBox = Offset.zero & glyph.viewBox;
      final bounds = glyph.path.getBounds();
      expect(viewBox.contains(bounds.topLeft), isTrue, reason: '$glyph');
      expect(
        viewBox.contains(bounds.bottomRight - const Offset(1e-3, 1e-3)),
        isTrue,
        reason: '$glyph',
      );
    }
  });
}
