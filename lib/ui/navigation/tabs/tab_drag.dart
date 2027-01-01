import 'dart:math';

import 'package:scaredy_cat/ui/navigation/tabs/tab_edge_pull.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_swipe_release.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// One sideways drag of the tab pages: where it has carried them, whether it
/// is more than a still touch that wobbled, and the tab a release settles on.
class TabDrag {
  /// Grabs pages [pageWidth] dp wide at [from], in tabs, which can be past
  /// either end.
  TabDrag({required double from, required int count, required double pageWidth})
    : _count = count,
      _position = from.clamp(0.0, count - 1.0),
      _pagesPosition = from {
    _pastEnd = TabEdgePull.fingerFor((from - _position) * pageWidth);
  }

  final int _count;

  // The finger's place: in tabs, up to the first or last one, and how far it
  // is past that one, in dp.
  double _position;
  late double _pastEnd;

  double _pagesPosition;

  // How far the finger is from where it began, and the farthest it has been,
  // in dp. Not read from the position, which stops at the first and last tab
  // while the finger goes on.
  double _offset = 0;
  double _farthest = 0;

  /// Where the finger has carried the pages, in tabs: a little past an end
  /// when the finger is.
  double get pagesPosition => _pagesPosition;

  /// Stays true once the finger has gone far enough, even if it comes back.
  bool get isDeliberate => _farthest > AppSizes.tabSwipeSlop;

  /// Moves the finger by [distance] dp toward higher indexes, over pages
  /// [pageWidth] dp wide.
  void moveBy(double distance, {required double pageWidth}) {
    final finger = _position + (_pastEnd + distance) / pageWidth;
    _position = finger.clamp(0.0, _count - 1.0);
    _pastEnd = (finger - _position) * pageWidth;
    _pagesPosition = _position + TabEdgePull.pagesFor(_pastEnd) / pageWidth;
    _offset += distance;
    _farthest = max(_farthest, _offset.abs());
  }

  /// The tab to settle on when the finger lifts at [velocity] dp/s with tab
  /// [from] selected, or null if the drag was not deliberate.
  int? releaseTarget({required int from, required double velocity}) =>
      isDeliberate
      ? TabSwipeRelease.settleOn(
          from: from,
          position: _position,
          velocity: velocity,
          count: _count,
        )
      : null;
}
