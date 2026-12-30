import 'dart:math' as math;
import 'dart:ui';

/// The paths behind the `AppGlyph`s that only the Settings menu draws, copied
/// from its mockup's SVG. Kept apart from `GlyphPaths` so each file stays
/// small. SVG sweep flag 1 is clockwise, as `arcToPoint` defaults to.
abstract final class SettingsGlyphPaths {
  /// `M4 4l16 16M9.9 5.8A9 9 0 0 1 12 5.5c5 0 8.5 4.5 9.3 6.5a13 13 0 0 1
  /// -2.6 3.6M6.2 7.6A13 13 0 0 0 2.7 12c.8 2 4.3 6.5 9.3 6.5a9 9 0 0 0
  /// 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2`.
  static Path eyeOff() => Path()
    ..moveTo(4, 4)
    ..lineTo(20, 20)
    ..moveTo(9.9, 5.8)
    ..arcToPoint(const Offset(12, 5.5), radius: const Radius.circular(9))
    ..relativeCubicTo(5, 0, 8.5, 4.5, 9.3, 6.5)
    ..relativeArcToPoint(
      const Offset(-2.6, 3.6),
      radius: const Radius.circular(13),
    )
    ..moveTo(6.2, 7.6)
    ..arcToPoint(
      const Offset(2.7, 12),
      radius: const Radius.circular(13),
      clockwise: false,
    )
    ..relativeCubicTo(0.8, 2, 4.3, 6.5, 9.3, 6.5)
    ..relativeArcToPoint(
      const Offset(4.2, -1.1),
      radius: const Radius.circular(9),
      clockwise: false,
    )
    ..moveTo(9.9, 9.9)
    ..relativeArcToPoint(
      const Offset(4.2, 4.2),
      radius: const Radius.circular(3),
      clockwise: false,
    );

  /// `M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1
  /// -7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1
  /// 7.94-7.94l-3.76 3.76z`: an open-end wrench at 45°, head at top right.
  static Path wrench() => Path()
    ..moveTo(14.7, 6.3)
    ..relativeArcToPoint(
      const Offset(0, 1.4),
      radius: const Radius.circular(1),
      clockwise: false,
    )
    ..relativeLineTo(1.6, 1.6)
    ..relativeArcToPoint(
      const Offset(1.4, 0),
      radius: const Radius.circular(1),
      clockwise: false,
    )
    ..relativeLineTo(3.77, -3.77)
    ..relativeArcToPoint(
      const Offset(-7.94, 7.94),
      radius: const Radius.circular(6),
    )
    ..relativeLineTo(-6.91, 6.91)
    ..relativeArcToPoint(
      const Offset(-3, -3),
      radius: const Radius.circular(2.12),
    )
    ..relativeLineTo(6.91, -6.91)
    ..relativeArcToPoint(
      const Offset(7.94, -7.94),
      radius: const Radius.circular(6),
    )
    ..relativeLineTo(-3.76, 3.76)
    ..close();

  /// `M20 14.2A8.3 8.3 0 0 1 9.8 4a8.3 8.3 0 1 0 10.2 10.2z`. The large arc
  /// is drawn round its circle at (12, 12) with `arcTo`, which splits it
  /// into quarter turns, so the path's bounds stay inside the view box.
  static Path moon() {
    final start = math.atan2(4 - 12, 9.8 - 12);
    final end = math.atan2(14.2 - 12, 20 - 12);
    return Path()
      ..moveTo(20, 14.2)
      ..arcToPoint(const Offset(9.8, 4), radius: const Radius.circular(8.3))
      ..arcTo(
        Rect.fromCircle(center: const Offset(12, 12), radius: 8.3),
        start,
        end - start - 2 * math.pi,
        false,
      )
      ..close();
  }
}
