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

  /// Black, because a lighter shadow would glow on the dark background.
  static const Color shadow = Color(0x99000000);
}
