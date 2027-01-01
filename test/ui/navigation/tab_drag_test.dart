import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_drag.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_edge_pull.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

const _slop = AppSizes.tabSwipeSlop;
const _width = 400.0;

/// A drag over two tabs that moved by each of [distances] in turn.
TabDrag _dragged(List<double> distances, {double from = 0.5}) {
  final drag = TabDrag(from: from, count: 2, pageWidth: _width);
  for (final distance in distances) {
    drag.moveBy(distance, pageWidth: _width);
  }
  return drag;
}

/// How far past the first or last tab [drag] has carried the pages, in dp.
double _pull(TabDrag drag) =>
    (drag.pagesPosition - drag.pagesPosition.clamp(0, 1)) * _width;

void main() {
  test('carries the pages by the share of their width the finger moved', () {
    expect(_dragged([100, -20]).pagesPosition, closeTo(0.7, 1e-9));
  });

  test('carries the pages only a little past the first or last tab', () {
    expect(_pull(_dragged([-300])), closeTo(-TabEdgePull.pagesFor(100), 1e-9));
    expect(_pull(_dragged([300])), closeTo(TabEdgePull.pagesFor(100), 1e-9));
  });

  test('unwinds the pull before it carries the pages the other way', () {
    expect(
      _pull(_dragged([-300, 60])),
      closeTo(-TabEdgePull.pagesFor(40), 1e-9),
    );
    expect(_dragged([-300, 100]).pagesPosition, closeTo(0, 1e-9));
    expect(_dragged([-300, 140]).pagesPosition, closeTo(0.1, 1e-9));
  });

  test('grabs pages that are past an end where they are', () {
    final from = -TabEdgePull.pagesFor(50) / _width;

    expect(_dragged([], from: from).pagesPosition, from);
    expect(
      _pull(_dragged([-30], from: from)),
      closeTo(-TabEdgePull.pagesFor(80), 1e-9),
    );
  });

  test('settles by where the finger is over the tabs, not by the pull', () {
    final pulled = _dragged([-300, 100]);

    expect(pulled.releaseTarget(from: 0, velocity: 0), 0);
    expect(pulled.releaseTarget(from: 0, velocity: 1000), 1);
    pulled.moveBy(0.6 * _width, pageWidth: _width);
    expect(pulled.releaseTarget(from: 0, velocity: 0), 1);
  });

  test('chooses no tab unless the drag was deliberate', () {
    expect(_dragged([_slop]).releaseTarget(from: 0, velocity: 1000), isNull);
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

    expect(_pull(drag), closeTo(-TabEdgePull.pagesFor(96), 1e-9));
    expect(drag.isDeliberate, isTrue);
  });

  test("the slop is no larger than Flutter's touch slop", () {
    expect(_slop, lessThanOrEqualTo(kTouchSlop));
  });
}
