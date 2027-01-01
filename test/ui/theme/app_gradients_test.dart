import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/ellipse_gradient_transform.dart';

/// The redesign spec's gradients, stop colors in order.
final _spec = {
  'background': (
    AppLook.standard.gradients.background,
    [const Color(0xFF2B1252), const Color(0xFF140A22), const Color(0xFF08060C)],
  ),
  'timerBackground': (
    AppLook.standard.gradients.timerBackground,
    [const Color(0xFF180B2C), const Color(0xFF08060C)],
  ),
  'card': (
    AppLook.standard.gradients.card,
    [const Color(0xFF27173C), const Color(0xFF190F28)],
  ),
  'primaryButton': (
    AppLook.standard.gradients.primaryButton,
    [const Color(0xFF9042F5), const Color(0xFF6F27D7)],
  ),
  'timerRing': (
    AppLook.standard.gradients.timerRing,
    [const Color(0xFF9D51FA), const Color(0xFF7C32EF)],
  ),
};

void main() {
  test('#199 AC-2: every gradient has the spec stop colors in order', () {
    _spec.forEach((name, pair) {
      final (gradient, colors) = pair;

      expect(gradient.colors, colors, reason: name);
    });
  });

  test('#199 AC-2: every stop is fully opaque', () {
    _spec.forEach((name, pair) {
      for (final color in pair.$1.colors) {
        expect(color.a, 1.0, reason: '$name has a translucent stop');
      }
    });
  });

  test('#199: the background light sits at the top of the screen', () {
    final background = AppLook.standard.gradients.background as RadialGradient;

    expect(background.center, Alignment.topCenter);
  });

  test('#240 AC-1: the background is centered at the top with radius 1, so '
      'the transform alone sets its size', () {
    expect(_background.center, Alignment.topCenter);
    expect(_background.radius, 1);
  });

  test('#240 AC-2: the background is an ellipse 120% wide and 46% tall', () {
    expect(
      _background.transform,
      isA<EllipseGradientTransform>()
          .having((t) => t.center, 'center', Alignment.topCenter)
          .having((t) => t.widthFactor, 'width', 1.2)
          .having((t) => t.heightFactor, 'height', 0.46),
    );
  });

  test('#240 AC-3: the background has the source stops and colors', () {
    expect(_background.stops, const [0.0, 0.55, 1.0]);
    expect(_background.colors, const [
      Color(0xFF2B1252),
      Color(0xFF140A22),
      Color(0xFF08060C),
    ]);
  });

  // CSS ellipse sizes are radii, so 120% of the width reaches 468 dp to
  // each side of the center.
  test('#240 AC-4: on a 390x844 screen the glow reaches 468 dp to each side '
      'and 388 dp down', () {
    const bounds = Rect.fromLTWH(0, 0, 390, 844);
    final matrix = _background.transform!.transform(bounds)!;

    final edgeX = MatrixUtils.transformPoint(
      matrix,
      const Offset(195 + 390, 0),
    );
    expect(edgeX.dx - 195, closeTo(1.2 * 390, 0.001));
    final edgeY = MatrixUtils.transformPoint(matrix, const Offset(195, 390));
    expect(edgeY.dy, closeTo(0.46 * 844, 0.001));
  });
}

final _background = AppLook.standard.gradients.background as RadialGradient;
