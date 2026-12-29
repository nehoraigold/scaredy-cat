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
}
