import 'dart:ui';

/// The paths behind the `AppGlyph`s that only jump scares draw. Kept apart
/// from `GlyphPaths` so each file stays small.
abstract final class ScareGlyphPaths {
  /// `M11.15 4Q12 2.9 12.85 4L21.3 18.45Q22 19.95 20.5 19.95H3.5Q2 19.95 2.7
  /// 18.45z`, with the "!" cut out of it: a rounded bar over a dot.
  static Path major() => Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(11.15, 4)
    ..quadraticBezierTo(12, 2.9, 12.85, 4)
    ..lineTo(21.3, 18.45)
    ..quadraticBezierTo(22, 19.95, 20.5, 19.95)
    ..lineTo(3.5, 19.95)
    ..quadraticBezierTo(2, 19.95, 2.7, 18.45)
    ..close()
    ..addRRect(
      RRect.fromLTRBR(10.9, 9.2, 13.1, 14.8, const Radius.circular(1.1)),
    )
    ..addOval(Rect.fromCircle(center: const Offset(12, 17.1), radius: 1.3));
}
