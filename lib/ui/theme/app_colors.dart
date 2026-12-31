import 'package:material_ui/material_ui.dart';

/// The palette. This file is the only home of its values: `docs/DESIGN.md`
/// describes the token classes only. Widgets don't read it directly: they
/// get colors through [ColorScheme], which `AppColorScheme` builds from it,
/// and gradients through `AppGradients`.
abstract final class AppColors {
  /// The native launch splash (`tool/splash/`) repeats this value, because
  /// native files can't read Dart; a test fails until both change together.
  static const Color background = Color(0xFF08060C);
  static const Color surface = Color(0xFF190F28);
  static const Color surfaceHigh = Color(0xFF27173C);
  static const Color outline = Color(0xFF2A1D3B);

  /// The solid violet behind white text. Too dark to be text itself.
  static const Color accentFill = Color(0xFF9042F5);

  /// Icons and accents on dark surfaces.
  static const Color accent = Color(0xFFD4B5F7);

  /// `Cat` in the app name.
  static const Color nameAccent = Color(0xFFA865FF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFB3A6C6);
  static const Color error = Color(0xFFFF8A8A);

  /// The one orange: the dot at the tip of the timer ring.
  static const Color timerDot = Color(0xFFFFC857);

  static const Color ringTrack = outline;

  /// Round the timer's dot while it's held: [textPrimary] at 20%.
  static const Color knobHalo = Color(0x33FFFFFF);

  /// A skip arrow that can't be tapped, and its number: [textMuted] at 45%.
  static const Color skipDisabled = Color(0x73B3A6C6);

  static const Color backgroundGlow = Color(0xFF2B1252);
  static const Color backgroundMid = Color(0xFF140A22);
  static const Color timerGlow = Color(0xFF180B2C);
  static const Color accentFillDeep = Color(0xFF6F27D7);
  static const Color ringStart = Color(0xFF9D51FA);
  static const Color ringEnd = Color(0xFF7C32EF);

  /// Glass tints, top to bottom, exactly as in the redesign mockups; the
  /// `Solid` twins replace them without blur.
  static const Color glass = Color(0x855C308E);
  static const Color glassDeep = Color(0xA8201133);
  static const Color glassAccent = Color(0x858038E4);
  static const Color glassAccentDeep = Color(0xAD4A1C8E);
  static const Color glassAccentSolid = Color(0xFF421F86);
  static const Color glassAccentDeepSolid = Color(0xFF2E145E);

  /// The thin edge round plain glass, and round the now-playing bar.
  static const Color glassEdge = Color(0x24FFFFFF);
  static const Color glassAccentEdge = Color(0x57D4B5F7);

  /// The light line just inside the top edge of every glass surface.
  static const Color glassHighlight = Color(0x33FFFFFF);

  /// The tab labels and icons on glass, and the selected tab's pill.
  static const Color tabSelected = Color(0xFFE3CCFB);
  static const Color tabUnselected = Color(0xFFEBE4F2);
  static const Color tabPill = Color(0x2BD4B5F7);

  /// The now-playing bar's label and ring, and the ring's track.
  static const Color onGlassAccentMuted = Color(0xFFEBDBF9);
  static const Color nowPlayingRingTrack = Color(0x3DEBDBF9);

  /// The dark fade behind the bottom bars, from its top to the screen edge.
  static const Color bottomFadeTop = Color(0x0008060C);
  static const Color bottomFadeBottom = Color(0xC708060C);

  /// Black, because a lighter shadow would glow on the dark background.
  static const Color shadow = Color(0x73000000);
  static const Color cardShadow = Color(0x59000000);

  /// The light lines just inside the top edge of a card and a primary button.
  static const Color cardHighlight = Color(0x1AEBDBF9);
  static const Color buttonHighlight = Color(0x59EBDBF9);

  /// The 1 dp lines between the rows or cells of a card.
  static const Color hairline = Color(0x17EBDBF9);

  /// The chevron at the end of a list row.
  static const Color chevron = Color(0xFF9A8BB0);

  /// The tile behind a Settings menu row's glyph: [accent] at 12%.
  static const Color glyphTile = Color(0x1FD4B5F7);

  /// The secondary button's fill and edge.
  static const Color secondaryFill = Color(0x17D4B5F7);
  static const Color secondaryEdge = Color(0x47D4B5F7);

  /// A pressed button: `textPrimary` at 10%, the pressed overlay Material
  /// derives from a white label.
  static const Color buttonPressed = Color(0x1AFFFFFF);

  /// The Switch movie sheet: its fill top to bottom, its top-edge light, its
  /// upward shadow, its body text, and the scrim over the screen behind it.
  static const Color sheetTop = Color(0xFF321D4D);
  static const Color sheetBottom = Color(0xFF1D1130);
  static const Color sheetHighlight = Color(0x2EEBDBF9);
  static const Color sheetShadow = Color(0x80000000);
  static const Color sheetBody = Color(0xFFCFC3DF);
  static const Color scrim = Color(0xA8040208);

  /// The track of a `ChoiceSelector`: [background] at 50%.
  static const Color selectorTrack = Color(0x8008060C);

  /// About's body text.
  static const Color aboutBody = Color(0xFFE6DDF0);

  /// The badge behind a warning test step's number: [accent] at 14%.
  static const Color stepBadge = Color(0x24D4B5F7);
}
