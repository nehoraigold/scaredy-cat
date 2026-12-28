import 'dart:ui';

/// The path behind each `AppGlyph`, copied from the mockups' SVG.
abstract final class GlyphPaths {
  static const _corner = Radius.circular(2);
  static const _playCorner = Radius.circular(1);

  static Path movies() => Path()
    ..moveTo(4, 9.5)
    ..lineTo(20, 9.5)
    ..lineTo(20, 18)
    ..arcToPoint(const Offset(18, 20), radius: _corner)
    ..lineTo(6, 20)
    ..arcToPoint(const Offset(4, 18), radius: _corner)
    ..close()
    ..addPolygon(const [
      Offset(4, 8),
      Offset(5, 4.4),
      Offset(8, 4.5),
      Offset(6.8, 8),
    ], true)
    ..addPolygon(const [
      Offset(8.8, 8),
      Offset(10, 4.5),
      Offset(13.2, 4.5),
      Offset(12, 8),
    ], true)
    ..moveTo(14, 8)
    ..lineTo(15.2, 4.5)
    ..lineTo(18, 4.5)
    ..arcToPoint(const Offset(20, 6.5), radius: _corner)
    ..lineTo(20, 8)
    ..close();

  static Path settings() =>
      _lines(const [
          (Offset(4, 7), Offset(12, 7)),
          (Offset(18, 7), Offset(20, 7)),
          (Offset(4, 17), Offset(6, 17)),
          (Offset(12, 17), Offset(20, 17)),
        ])
        ..addOval(Rect.fromCircle(center: const Offset(15, 7), radius: 2.6))
        ..addOval(Rect.fromCircle(center: const Offset(9, 17), radius: 2.6));

  static Path about() => _lines(const [
    (Offset(12, 11), Offset(12, 16)),
    (Offset(12, 8), Offset(12, 8.1)),
  ])..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8.5));

  static Path search() => _lines(const [
    (Offset(15.5, 15.5), Offset(20.5, 20.5)),
  ])..addOval(Rect.fromCircle(center: const Offset(10.5, 10.5), radius: 6.5));

  static Path close() => _lines(const [
    (Offset(6, 6), Offset(18, 18)),
    (Offset(18, 6), Offset(6, 18)),
  ]);

  /// `M14.5 5l-7 7 7 7`.
  static Path back() => Path()
    ..moveTo(14.5, 5)
    ..lineTo(7.5, 12)
    ..lineTo(14.5, 19);

  /// `M7 4.8v14.4a1 1 0 0 0 1.5.9l11.5-7.2a1 1 0 0 0 0-1.8L8.5 3.9A1 1 0 0
  /// 0 7 4.8z`. Its arcs have SVG sweep flag 0, which is counter-clockwise.
  static Path play() => Path()
    ..moveTo(7, 4.8)
    ..lineTo(7, 19.2)
    ..arcToPoint(const Offset(8.5, 20.1), radius: _playCorner, clockwise: false)
    ..lineTo(20, 12.9)
    ..arcToPoint(const Offset(20, 11.1), radius: _playCorner, clockwise: false)
    ..lineTo(8.5, 3.9)
    ..arcToPoint(const Offset(7, 4.8), radius: _playCorner, clockwise: false)
    ..close();

  /// Two `rect`s: x 6 and 13.6, y 5, 4.4 × 14, rx 1.6.
  static Path pause() => Path()
    ..addRRect(_pauseBar(6))
    ..addRRect(_pauseBar(13.6));

  static RRect _pauseBar(double left) => RRect.fromRectAndRadius(
    Rect.fromLTWH(left, 5, 4.4, 14),
    const Radius.circular(1.6),
  );

  /// `circle(12, 12, r 9)` and `M8 12.3l2.8 2.8L16 9.6`.
  static Path checkCircle() => Path()
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9))
    ..moveTo(8, 12.3)
    ..lineTo(10.8, 15.1)
    ..lineTo(16, 9.6);

  /// `M1.5 1.5l6 6-6 6`, on a 9×15 view box.
  static Path rowChevron() => Path()
    ..moveTo(1.5, 1.5)
    ..lineTo(7.5, 7.5)
    ..lineTo(1.5, 13.5);

  /// `M6 9.5l6 6 6-6`.
  static Path expand() => Path()
    ..moveTo(6, 9.5)
    ..lineTo(12, 15.5)
    ..lineTo(18, 9.5);

  /// [expand] flipped top to bottom; the mockups don't draw it.
  static Path collapse() => Path()
    ..moveTo(6, 14.5)
    ..lineTo(12, 8.5)
    ..lineTo(18, 14.5);

  /// `M12 4.5L20.5 19h-17z` and `M12 10.5v3.5M12 16.6v.1`.
  static Path scareWarning() =>
      _lines(const [
        (Offset(12, 10.5), Offset(12, 14)),
        (Offset(12, 16.6), Offset(12, 16.7)),
      ])..addPolygon(const [
        Offset(12, 4.5),
        Offset(20.5, 19),
        Offset(3.5, 19),
      ], true);

  /// Three filled circles, r 2, at x 5.5, 12 and 18.5 on y 12.
  static Path more() {
    final path = Path();
    for (final x in const [5.5, 12.0, 18.5]) {
      path.addOval(Rect.fromCircle(center: Offset(x, 12), radius: 2));
    }
    return path;
  }

  static Path _lines(List<(Offset, Offset)> segments) {
    final path = Path();
    for (final (from, to) in segments) {
      path
        ..moveTo(from.dx, from.dy)
        ..lineTo(to.dx, to.dy);
    }
    return path;
  }
}
