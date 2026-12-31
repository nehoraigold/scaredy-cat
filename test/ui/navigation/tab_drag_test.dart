import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_drag.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

const _slop = AppSizes.tabSwipeSlop;

/// A drag over two tabs that moved by each of [distances] in turn.
TabDrag _dragged(List<double> distances, {double from = 0.5}) {
  final drag = TabDrag(from: from, count: 2);
  for (final distance in distances) {
    drag.moveBy(distance, pageWidth: 400);
  }
  return drag;
}

void main() {
  test('carries the pages by the share of their width the finger moved', () {
    expect(_dragged([100, -20]).position, closeTo(0.7, 1e-9));
  });

  test('never carries the pages past the first or last tab', () {
    expect(_dragged([-300]).position, 0);
    expect(_dragged([300]).position, 1);
  });

  for (final (distances, isDeliberate) in [
    (<double>[], false),
    ([_slop], false),
    ([-_slop], false),
    ([_slop + 1], true),
    ([-_slop - 1], true),
    ([_slop / 2, _slop / 2 + 1], true),
    ([_slop, -_slop, _slop, -_slop], false),
    ([_slop + 1, -_slop - 1], true),
  ]) {
    test('moving by $distances dp is ${isDeliberate ? '' : 'not '}'
        'deliberate', () {
      expect(_dragged(distances).isDeliberate, isDeliberate);
    });
  }

  test('a long drag against the first tab is deliberate, though the pages '
      'barely move', () {
    final drag = _dragged([-100], from: 0.01);

    expect(drag.position, 0);
    expect(drag.isDeliberate, isTrue);
  });

  test("the slop is no larger than Flutter's touch slop", () {
    expect(_slop, lessThanOrEqualTo(kTouchSlop));
  });
}
