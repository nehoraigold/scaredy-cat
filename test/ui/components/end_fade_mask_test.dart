import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/motion/end_fade_mask.dart';

EndFadeMask _maskAt(double progress) => EndFadeMask(
  progress: AlwaysStoppedAnimation(progress),
  inset: 62,
  fadeWidth: 28,
  child: const SizedBox(width: 200, height: 20),
);

void main() {
  testWidgets('E-8: at progress 0 the child paints with no ShaderMask', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: _maskAt(0)),
    );

    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('E-8: past progress 0 the child is masked', (tester) async {
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: _maskAt(0.5)),
    );

    expect(find.byType(ShaderMask), findsOneWidget);
  });

  test('E-8: at progress 1 the fade runs from end − 90 to end − 62', () {
    final stops = _maskAt(1).gradientAt(width: 200, progress: 1).stops!;

    expect(stops[0], closeTo((200 - 90) / 200, 1e-9));
    expect(stops[1], closeTo((200 - 62) / 200, 1e-9));
  });

  test('E-8: at progress 0.5 the stops are halfway', () {
    final stops = _maskAt(0.5).gradientAt(width: 200, progress: 0.5).stops!;

    expect(stops[0], closeTo((200 - 45) / 200, 1e-9));
    expect(stops[1], closeTo((200 - 31) / 200, 1e-9));
  });

  test('E-8: the gradient runs from start to end, so RTL flips it', () {
    final gradient = _maskAt(1).gradientAt(width: 200, progress: 1);

    expect(gradient.begin.resolve(TextDirection.rtl), Alignment.centerRight);
    expect(gradient.end.resolve(TextDirection.rtl), Alignment.centerLeft);
    expect(gradient.begin.resolve(TextDirection.ltr), Alignment.centerLeft);
  });

  test('E-9: the more glyph is three r 2 circles on a 24 × 24 box', () {
    final path = AppGlyph.more.path;
    final contours = path.computeMetrics().toList();

    expect(AppGlyph.more.strokeWidth, isNull);
    expect(AppGlyph.more.viewBox, const Size.square(24));
    expect(contours, hasLength(3));
    expect(path.getBounds(), const Rect.fromLTRB(3.5, 10, 20.5, 14));
    for (final x in [5.5, 12.0, 18.5]) {
      expect(path.contains(Offset(x, 12)), isTrue);
      expect(path.contains(Offset(x, 9.9)), isFalse);
    }
    expect(path.contains(const Offset(8.75, 12)), isFalse);
  });
}
