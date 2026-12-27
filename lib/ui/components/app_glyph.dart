import 'dart:ui';

/// The redesign's own icons for the bottom bars, drawn from the mockups' SVG
/// paths on a 24×24 view box: filled when [strokeWidth] is null, otherwise
/// stroked with round caps and joins.
enum AppGlyph {
  movies(_movies),
  settings(_settings, strokeWidth: 1.9),
  about(_about, strokeWidth: 1.9),
  search(_search, strokeWidth: 2.2),
  close(_close, strokeWidth: 2.2);

  const AppGlyph(this._build, {this.strokeWidth});

  /// The side of the square view box the path is drawn on.
  static const double viewBox = 24;

  final Path Function() _build;
  final double? strokeWidth;

  Path get path => _build();
}

const _corner = Radius.circular(2);

Path _movies() => Path()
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

Path _settings() =>
    _lines(const [
        (Offset(4, 7), Offset(12, 7)),
        (Offset(18, 7), Offset(20, 7)),
        (Offset(4, 17), Offset(6, 17)),
        (Offset(12, 17), Offset(20, 17)),
      ])
      ..addOval(Rect.fromCircle(center: const Offset(15, 7), radius: 2.6))
      ..addOval(Rect.fromCircle(center: const Offset(9, 17), radius: 2.6));

Path _about() => _lines(const [
  (Offset(12, 11), Offset(12, 16)),
  (Offset(12, 8), Offset(12, 8.1)),
])..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8.5));

Path _search() =>
    _lines(const [(Offset(15.5, 15.5), Offset(20.5, 20.5))])
      ..addOval(Rect.fromCircle(center: const Offset(10.5, 10.5), radius: 6.5));

Path _close() => _lines(const [
  (Offset(6, 6), Offset(18, 18)),
  (Offset(18, 6), Offset(6, 18)),
]);

Path _lines(List<(Offset, Offset)> segments) {
  final path = Path();
  for (final (from, to) in segments) {
    path
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  return path;
}
