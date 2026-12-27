import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

/// The redesign spec's gradients, stop colors in order.
const _spec = {
  'background': (
    AppGradients.background,
    [Color(0xFF2B1252), Color(0xFF140A22), Color(0xFF08060C)],
  ),
  'timerBackground': (
    AppGradients.timerBackground,
    [Color(0xFF180B2C), Color(0xFF08060C)],
  ),
  'card': (AppGradients.card, [Color(0xFF27173C), Color(0xFF190F28)]),
  'primaryButton': (
    AppGradients.primaryButton,
    [Color(0xFF9042F5), Color(0xFF6F27D7)],
  ),
  'timerRing': (AppGradients.timerRing, [Color(0xFF9D51FA), Color(0xFF7C32EF)]),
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
    const background = AppGradients.background as RadialGradient;

    expect(background.center, Alignment.topCenter);
  });
}
