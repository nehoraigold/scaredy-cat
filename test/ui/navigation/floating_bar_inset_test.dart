import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bar_inset.dart';

const _homeIndicator = 34.0;
const _iosRest = 26.0;

double _ios(double keyboard) => FloatingBarInset.resolve(
  keyboard: keyboard,
  systemBottom: _homeIndicator,
  isIOS: true,
);

double _other(double keyboard, double systemBottom) => FloatingBarInset.resolve(
  keyboard: keyboard,
  systemBottom: systemBottom,
  isIOS: false,
);

List<double> _sweep(Iterable<int> keyboards) => [
  for (final keyboard in keyboards) _ios(keyboard.toDouble()),
];

void main() {
  test('AC-1: mid-dismiss on iOS the inset stays at the resting 26', () {
    expect(_ios(9), _iosRest);
    expect(_ios(1), _iosRest);
    expect(_ios(0), _iosRest);
  });

  test('AC-2: as the keyboard falls 300 to 0, the inset never rises, never '
      'drops below 26 and never jumps', () {
    final insets = _sweep([for (var k = 300; k >= 0; k--) k]);
    for (var i = 1; i < insets.length; i++) {
      expect(insets[i], lessThanOrEqualTo(insets[i - 1]));
      expect(insets[i - 1] - insets[i], lessThanOrEqualTo(1));
    }
    expect(insets, everyElement(greaterThanOrEqualTo(_iosRest)));
  });

  test('AC-3: as the keyboard rises 0 to 300, the inset never falls and '
      'stays 8 above the keyboard once it passes the resting gap', () {
    for (var k = 0; k <= 300; k++) {
      final keyboard = k.toDouble();
      final expected = keyboard + 8 > _iosRest ? keyboard + 8 : _iosRest;
      expect(_ios(keyboard), expected, reason: 'keyboard $k');
      if (k > 0) expect(_ios(keyboard), greaterThanOrEqualTo(_ios(k - 1.0)));
    }
  });

  test('AC-4: keyboard open is 308, keyboard closed is 26 on iOS and 12 '
      'with no inset', () {
    expect(_ios(300), 308);
    expect(_ios(0), _iosRest);
    expect(
      FloatingBarInset.resolve(keyboard: 0, systemBottom: 0, isIOS: true),
      12,
    );
  });

  test('E-1: Android gesture navigation rests at the whole inset', () {
    expect(_other(0, 24), 24);
    expect(_other(300, 24), 308);
  });

  test('E-2: web and desktop rest at 12', () {
    expect(_other(0, 0), 12);
    expect(_other(300, 0), 308);
  });

  test('E-3: the keyboard takes over just past the resting gap', () {
    expect(_ios(17), 26);
    expect(_ios(18), 26);
    expect(_ios(19), 27);
  });

  test('E-4: an edge-to-edge keyboard smaller than the nav bar keeps the '
      'resting gap', () {
    expect(_other(10, 48), 48);
  });
}
