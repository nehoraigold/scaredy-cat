import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// One [AppGlyph] at [size], in [color], scaled from its view box.
/// Decoration only: the button or tab around it carries the label.
class GlyphIcon extends StatelessWidget {
  const GlyphIcon(
    this.glyph, {
    required this.color,
    this.size = const Size.square(AppSizes.dockIcon),
    super.key,
  });

  final AppGlyph glyph;
  final Color color;
  final Size size;

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: size,
    child: CustomPaint(painter: _GlyphPainter(glyph, color)),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final AppGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = glyph.strokeWidth;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    if (strokeWidth != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    canvas
      ..scale(size.width / glyph.viewBox.width)
      ..drawPath(glyph.path, paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
