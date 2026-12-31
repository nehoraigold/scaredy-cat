import 'dart:ui';

/// The paths behind the `AppGlyph`s that only Ready draws, copied from its
/// mockup's SVG. Kept apart from `GlyphPaths` so each file stays small.
abstract final class ReadyGlyphPaths {
  /// `M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 1.5h-15zM10 20.5h4`. Its arc has SVG
  /// sweep flag 1, which is clockwise, so it runs over the top.
  static Path bell() => Path()
    ..moveTo(6, 16.5)
    ..lineTo(6, 11)
    ..arcToPoint(const Offset(18, 11), radius: const Radius.circular(6))
    ..lineTo(18, 16.5)
    ..lineTo(19.5, 18)
    ..lineTo(4.5, 18)
    ..close()
    ..moveTo(10, 20.5)
    ..lineTo(14, 20.5);

  /// `rect(x 8, y 4, 8 × 16, rx 2)` and `M4.5 9v6M19.5 9v6`.
  static Path vibrate() => Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, 4, 8, 16),
        const Radius.circular(2),
      ),
    )
    ..moveTo(4.5, 9)
    ..lineTo(4.5, 15)
    ..moveTo(19.5, 9)
    ..lineTo(19.5, 15);
}
