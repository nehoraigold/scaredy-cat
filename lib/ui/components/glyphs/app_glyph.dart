import 'dart:ui';

import 'package:scaredy_cat/ui/components/glyphs/glyph_paths.dart';
import 'package:scaredy_cat/ui/components/glyphs/movies_glyph_paths.dart';
import 'package:scaredy_cat/ui/components/glyphs/scare_glyph_paths.dart';
import 'package:scaredy_cat/ui/components/glyphs/settings_glyph_paths.dart';
import 'package:scaredy_cat/ui/components/glyphs/skip_glyph_paths.dart';
import 'package:scaredy_cat/ui/components/glyphs/warning_glyph_paths.dart';

/// The redesign's own icons, drawn from the mockups' SVG paths on each
/// glyph's [viewBox]: filled when [strokeWidth] is null, otherwise stroked
/// with round caps and joins.
enum AppGlyph {
  movies(GlyphPaths.movies),
  settings(GlyphPaths.settings, strokeWidth: 1.9),
  about(GlyphPaths.about, strokeWidth: 1.9),
  search(GlyphPaths.search, strokeWidth: 2.2),
  close(GlyphPaths.close, strokeWidth: 2.2),
  back(GlyphPaths.back, strokeWidth: 2.4),
  more(GlyphPaths.more),
  play(GlyphPaths.play, viewBox: _square),
  pause(GlyphPaths.pause),
  checkCircle(GlyphPaths.checkCircle, strokeWidth: 1.8),
  rowChevron(GlyphPaths.rowChevron, strokeWidth: 2.2, viewBox: Size(9, 15)),
  expand(GlyphPaths.expand, strokeWidth: 2.4),
  collapse(GlyphPaths.collapse, strokeWidth: 2.4),
  scareWarning(GlyphPaths.scareWarning, strokeWidth: 1.9),
  scareWarningMajor(ScareGlyphPaths.major),
  bell(WarningGlyphPaths.bell, strokeWidth: 1.8),
  vibrate(WarningGlyphPaths.vibrate, strokeWidth: 2),
  gear(SettingsGlyphPaths.gear, strokeWidth: 1.9),
  moon(SettingsGlyphPaths.moon, strokeWidth: 1.9),
  wrench(SettingsGlyphPaths.wrench, strokeWidth: 1.9),
  help(SettingsGlyphPaths.help, strokeWidth: 1.9),
  refresh(MoviesGlyphPaths.refresh, strokeWidth: 2.2),
  sortFilter(MoviesGlyphPaths.sortFilter, strokeWidth: 2.2),
  check(MoviesGlyphPaths.check, strokeWidth: 2.4),
  skipBack(
    SkipGlyphPaths.back,
    strokeWidth: 4,
    viewBox: SkipGlyphPaths.viewBox,
  ),
  skipForward(
    SkipGlyphPaths.forward,
    strokeWidth: 4,
    viewBox: SkipGlyphPaths.viewBox,
  );

  const AppGlyph(this._build, {this.strokeWidth, this.viewBox = _square});

  /// Most mockup icons use a 24×24 view box, whatever size they're drawn at.
  static const Size _square = Size.square(24);

  final Path Function() _build;
  final double? strokeWidth;

  /// The size of the SVG view box the path is drawn on.
  final Size viewBox;

  Path get path => _build();
}
