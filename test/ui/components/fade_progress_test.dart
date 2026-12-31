import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/motion/fade_progress.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

const _steps = 20;

Iterable<double> get _values => [
  for (var step = 0; step <= _steps; step++) step / _steps,
];

void main() {
  for (final isLeaving in [false, true]) {
    test('AC-7: ${isLeaving ? 'leaving' : 'entering'} runs from 0 at 0 to 1 '
        'at 1, never falling', () {
      final opacities = [
        for (final value in _values)
          FadeProgress.opacity(value, isLeaving: isLeaving),
      ];

      expect(opacities.first, 0);
      expect(opacities.last, 1);
      for (var index = 1; index < opacities.length; index++) {
        expect(opacities[index], greaterThanOrEqualTo(opacities[index - 1]));
      }
    });
  }

  test('AC-7: entering follows standard and leaving the flipped exit', () {
    for (final value in _values) {
      expect(
        FadeProgress.opacity(value, isLeaving: false),
        AppMotion.standard.transform(value),
      );
      expect(
        FadeProgress.opacity(value, isLeaving: true),
        AppMotion.exit.flipped.transform(value),
      );
    }
  });
}
