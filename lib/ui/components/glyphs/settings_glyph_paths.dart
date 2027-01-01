import 'dart:math' as math;
import 'dart:ui';

/// The paths behind the `AppGlyph`s that only the Settings menu draws, copied
/// from its mockup's SVG. Kept apart from `GlyphPaths` so each file stays
/// small. SVG sweep flag 1 is clockwise, as `arcToPoint` defaults to.
abstract final class SettingsGlyphPaths {
  static const Offset _gearCenter = Offset(12, 12);
  static const int _gearTeeth = 8;

  /// One tooth's corners, as degrees from its middle and distance from the
  /// gear's center.
  static const List<(double, double)> _gearTooth = [
    (-16, 6.6),
    (-9, 8.9),
    (9, 8.9),
    (16, 6.6),
  ];

  /// Eight teeth joined into one outline, around a hole.
  static Path gear() => Path()
    ..addPolygon([
      for (var tooth = 0; tooth < _gearTeeth; tooth++)
        for (final (degrees, distance) in _gearTooth)
          _gearCorner(tooth * 360 / _gearTeeth + degrees, distance),
    ], true)
    ..addOval(Rect.fromCircle(center: _gearCenter, radius: 2.9));

  static Offset _gearCorner(double degrees, double distance) =>
      _gearCenter + Offset.fromDirection(degrees * math.pi / 180, distance);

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

  /// `circle(12, 12, r 8.5)`, `M9.6 9.8A2.4 2.4 0 0 1 13.4 11.9Q12 12.6 12
  /// 13.8` and `M12 16.4v.1`: a question mark in a ring.
  static Path help() => Path()
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8.5))
    ..moveTo(9.6, 9.8)
    ..arcToPoint(const Offset(13.4, 11.9), radius: const Radius.circular(2.4))
    ..quadraticBezierTo(12, 12.6, 12, 13.8)
    ..moveTo(12, 16.4)
    ..relativeLineTo(0, 0.1);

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
