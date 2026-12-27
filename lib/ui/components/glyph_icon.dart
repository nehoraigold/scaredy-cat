import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// One [AppGlyph], `dockIcon` across, in [color]. Decoration only: the
/// button or tab around it carries the label.
class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {required this.color, super.key});

  final AppGlyph glyph;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSizes.dockIcon,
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
      ..scale(size.width / AppGlyph.viewBox)
      ..drawPath(glyph.path, paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
