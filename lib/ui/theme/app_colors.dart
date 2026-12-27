import 'package:material_ui/material_ui.dart';

/// The palette. This file is the only home of its values: `docs/DESIGN.md`
/// describes the token classes only. Widgets don't read it directly: they
/// get colors through [ColorScheme], which `AppColorScheme` builds from it,
/// and gradients through `AppGradients`.
abstract final class AppColors {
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

  /// Unused until the timer ring lands in #202.
  static const Color ringTrack = outline;

  static const Color backgroundGlow = Color(0xFF2B1252);
  static const Color backgroundMid = Color(0xFF140A22);
  static const Color timerGlow = Color(0xFF180B2C);
  static const Color accentFillDeep = Color(0xFF6F27D7);
  static const Color ringStart = Color(0xFF9D51FA);
  static const Color ringEnd = Color(0xFF7C32EF);

  /// Glass tints. Opaque enough that text on them keeps 4.5:1 even with
  /// white behind the blur; the `Solid` twins replace them without blur.
  static const Color glass = Color(0xEB2A1B40);
  static const Color glassDeep = Color(0xEB170E25);
  static const Color glassAccent = Color(0xF2421F86);
  static const Color glassAccentDeep = Color(0xF22E145E);
  static const Color glassAccentSolid = Color(0xFF421F86);
  static const Color glassAccentDeepSolid = Color(0xFF2E145E);

  /// The thin light edge round every glass surface.
  static const Color glassEdge = Color(0x24FFFFFF);

  /// Black, because a lighter shadow would glow on the dark background.
  static const Color shadow = Color(0x99000000);
}
