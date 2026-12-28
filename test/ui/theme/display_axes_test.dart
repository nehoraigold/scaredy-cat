import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/display_axes.dart';

Map<String, double> _axes(double fontSize, FontWeight weight) => {
  for (final axis in DisplayAxes.of(fontSize: fontSize, fontWeight: weight))
    axis.axis: axis.value,
};

void main() {
  test('#245 AC-2: opsz follows the size clamped to 12-96, wght the weight, '
      'and nothing else', () {
    for (final (size, opsz) in [
      (8.0, 12.0),
      (12.0, 12.0),
      (22.0, 22.0),
      (80.0, 80.0),
      (96.0, 96.0),
      (120.0, 96.0),
    ]) {
      for (final weight in [FontWeight.w600, FontWeight.w700]) {
        expect(_axes(size, weight), {
          'opsz': opsz,
          'wght': weight.value.toDouble(),
        }, reason: '$size $weight');
      }
    }
  });

  test('#245 E-1: the clamp boundaries', () {
    double opsz(double size) => _axes(size, FontWeight.w700)['opsz']!;

    expect(opsz(DisplayAxes.minOpticalSize), 12);
    expect(opsz(DisplayAxes.maxOpticalSize), 96);
    expect(opsz(11.99), 12);
    expect(opsz(96.01), 96);
    expect(opsz(0), 12);
  });
}
