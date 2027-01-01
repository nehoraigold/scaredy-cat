import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_dock_geometry.dart';

const _glyphInset = 21.0;
const _button = 64.0;
const _gap = 10.0;
const _steps = 200;

SearchDockGeometry _at(double width, double progress) => SearchDockGeometry(
  width: width,
  glyphInset: _glyphInset,
  progress: progress,
);

void main() {
  // The row inside 16 dp margins on a 320 and a 360 dp wide phone.
  for (final width in [288.0, 328.0]) {
    final resting = width - _button - _gap;

    test('#546 AC-4: $width wide and closed, the tab bar has its full width '
        'and the magnifying glass is centered on the button', () {
      final closed = _at(width, 0);

      expect(closed.tabBarWidth, resting);
      expect(closed.fieldWidth, 0);
      expect(closed.buttonStart, width - _button);
      expect(closed.glyphStart + 12, width - _button / 2);
    });

    test('#546 AC-4: $width wide and open, the field takes the whole place '
        'of the tab bar', () {
      final open = _at(width, 1);

      expect(open.tabBarWidth, 0);
      expect(open.fieldStart, 0);
      expect(open.fieldWidth, resting);
      expect(open.glyphStart, _glyphInset);
    });

    test('#546 AC-4: $width wide, the parts never overlap or turn inside out, '
        'and each edge moves one way only', () {
      var last = _at(width, 0);
      for (var step = 0; step <= _steps; step++) {
        final now = _at(width, step / _steps);

        expect(now.tabBarWidth, greaterThanOrEqualTo(0));
        expect(now.fieldWidth, greaterThanOrEqualTo(0));
        expect(now.fieldStart + now.fieldWidth, closeTo(resting, 1e-9));
        expect(now.tabBarWidth, lessThanOrEqualTo(now.fieldStart));
        expect(now.tabBarWidth, lessThanOrEqualTo(last.tabBarWidth));
        expect(now.fieldStart, lessThanOrEqualTo(last.fieldStart));
        expect(now.glyphStart, lessThanOrEqualTo(last.glyphStart));
        last = now;
      }
    });
  }
}
