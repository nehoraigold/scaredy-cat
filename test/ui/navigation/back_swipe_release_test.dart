import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/routes/back_swipe_release.dart';

void main() {
  test('AC-9: a slow release pops only past halfway', () {
    expect(BackSwipeRelease.pops(progress: 0.4, velocity: 0), isTrue);
    expect(BackSwipeRelease.pops(progress: 0.6, velocity: 0), isFalse);
    expect(BackSwipeRelease.pops(progress: 0.5, velocity: 0.9), isFalse);
  });

  test('AC-9: a fling decides by its direction whatever the distance', () {
    expect(BackSwipeRelease.pops(progress: 0.9, velocity: 1), isTrue);
    expect(BackSwipeRelease.pops(progress: 0.1, velocity: -1), isFalse);
  });
}
