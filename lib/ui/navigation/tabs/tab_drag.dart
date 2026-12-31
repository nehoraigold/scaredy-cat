import 'dart:math';

import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// One sideways drag of the tab pages: where it has carried them, and whether
/// it is more than a still touch that wobbled.
class TabDrag {
  TabDrag({required double from, required int count})
    : _position = from,
      _lastTab = count - 1.0;

  final double _lastTab;
  double _position;

  // How far the finger is from where it began, and the farthest it has been,
  // in dp. Not read from the position, which stops at the first and last tab
  // while the finger goes on.
  double _offset = 0;
  double _farthest = 0;

  /// Where the finger has carried the pages, in tabs.
  double get position => _position;

  /// Stays true once the finger has gone far enough, even if it comes back.
  bool get isDeliberate => _farthest > AppSizes.tabSwipeSlop;

  /// Moves the finger by [distance] dp toward higher indexes, over pages
  /// [pageWidth] dp wide.
  void moveBy(double distance, {required double pageWidth}) {
    _position = (_position + distance / pageWidth).clamp(0.0, _lastTab);
    _offset += distance;
    _farthest = max(_farthest, _offset.abs());
  }
}
