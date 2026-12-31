import 'dart:math';
import 'dart:ui';

/// The paths behind the `AppGlyph`s that only the Movies tab draws. Kept
/// apart from `GlyphPaths` so each file stays small.
abstract final class MoviesGlyphPaths {
  /// An open circle of 300° ending at the top, with the arrowhead there
  /// pointing right, so it reads as turning clockwise.
  static Path refresh() => Path()
    ..addArc(
      Rect.fromCircle(center: const Offset(12, 12), radius: 7),
      -pi / 6,
      pi * 5 / 3,
    )
    ..moveTo(10, 2)
    ..lineTo(13, 5)
    ..lineTo(10, 8);

  /// Three centered lines, each shorter than the one above.
  static Path sortFilter() => Path()
    ..moveTo(4, 7)
    ..lineTo(20, 7)
    ..moveTo(7, 12)
    ..lineTo(17, 12)
    ..moveTo(10, 17)
    ..lineTo(14, 17);

  static Path check() => Path()
    ..moveTo(5, 12.5)
    ..lineTo(9.5, 17)
    ..lineTo(19, 7.5);
}
