import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_swipe_release.dart';

int _settle(int from, double position, double velocity, {int count = 2}) =>
    TabSwipeRelease.settleOn(
      from: from,
      position: position,
      velocity: velocity,
      count: count,
    );

void main() {
  group('AC-14: TabSwipeRelease.settleOn', () {
    test('a fling of exactly 700 dp/s goes to the neighbor', () {
      expect(_settle(0, 0.1, 700), 1);
      expect(_settle(1, 0.9, -700), 0);
    });

    test('a fling toward nothing stays at the end', () {
      expect(_settle(0, 0, -700), 0);
      expect(_settle(1, 1, 700), 1);
    });

    test('699 dp/s falls through to the distance rule', () {
      expect(_settle(0, 0.1, 699), 0);
      expect(_settle(0, 0.6, 699), 1);
      expect(_settle(1, 0.9, -699), 1);
    });

    test('exactly half the width commits, 0.49 springs back', () {
      expect(_settle(0, 0.5, 0), 1);
      expect(_settle(0, 0.49, 0), 0);
      expect(_settle(1, 0.5, 0), 0);
      expect(_settle(1, 0.51, 0), 1);
    });

    test('a fling against the drag wins over a distance past half', () {
      expect(_settle(0, 0.8, -700), 0);
      expect(_settle(1, 0.2, 700), 1);
    });

    test('the result is always a real tab', () {
      expect(_settle(0, 0, 900, count: 1), 0);
      expect(_settle(0, 0, -900, count: 1), 0);
      expect(_settle(1, 1.2, 900, count: 3), 2);
      expect(_settle(1, 0.8, -900, count: 3), 0);
      expect(_settle(2, 2, 900, count: 3), 2);
    });
  });
}
