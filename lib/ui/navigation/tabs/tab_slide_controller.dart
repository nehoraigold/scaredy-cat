import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_drag.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_swipe_release.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Moves between the tabs: the only thing that changes the tab [position],
/// which the pages and the pill both follow, and the [selectedIndex]. A tab
/// tap selects at once; a swipe selects when it settles.
class TabSlideController extends ChangeNotifier {
  TabSlideController({
    required TickerProvider vsync,
    required int count,
    required this._slideDuration,
  }) : _count = count,
       _position = AnimationController(
         vsync: vsync,
         upperBound: (count - 1).toDouble(),
       );

  final int _count;

  // Zero under reduce motion. Asked for each slide, as it can change.
  final Duration Function() _slideDuration;
  final AnimationController _position;

  int _selectedIndex = 0;

  // The tab the last slide headed for. It differs from the selected tab while
  // a swipe settles.
  int _target = 0;

  _Touch _touch = _Touch.none;

  // The last drag, under way while the touch is dragging.
  late TabDrag _drag;

  /// The tab position, in tabs: whole at rest, fractional while moving.
  Animation<double> get position => _position;

  /// The selected tab. Listeners hear only when it changes.
  int get selectedIndex => _selectedIndex;

  /// Selects tab [index] and slides to it from wherever the pages are, even
  /// from under a finger.
  void slideTo(int index) {
    if (index == _target && _position.isAnimating) return;
    _touch = _Touch.none;
    _select(index);
    unawaited(_settleOn(index));
  }

  /// Selects tab [index] and shows it at once.
  void cutTo(int index) {
    _touch = _Touch.none;
    _target = index;
    _position.value = index.toDouble();
    _select(index);
  }

  /// A touch grabs a slide under way where it is.
  void hold() {
    if (!_position.isAnimating) return;
    _position.stop();
    _touch = _Touch.holding;
  }

  /// The touch that held a slide became a tap or a scroll, so the slide ends
  /// where it was going.
  void resume() {
    if (_touch != _Touch.holding) return;
    _touch = _Touch.none;
    unawaited(_settleOn(_target));
  }

  void startDrag() {
    _position.stop();
    _touch = _Touch.dragging;
    _drag = TabDrag(from: _position.value, count: _count);
  }

  /// Carries pages [pageWidth] dp wide by [distance] dp toward higher indexes.
  /// Under reduce motion the drag is only measured, so nothing follows the
  /// finger and the release cuts.
  void dragBy(double distance, {required double pageWidth}) {
    if (_touch != _Touch.dragging) return;
    _drag.moveBy(distance, pageWidth: pageWidth);
    if (_slideDuration() != Duration.zero) _position.value = _drag.position;
  }

  /// Lets go of the drag at [velocity] dp/s toward higher indexes.
  void release(double velocity) {
    if (_touch != _Touch.dragging) return;
    _touch = _Touch.none;
    unawaited(_settleOn(_releaseTarget(velocity)));
  }

  /// The system took the drag, which never chose a tab.
  void cancelDrag() {
    if (_touch != _Touch.dragging) return;
    _touch = _Touch.none;
    unawaited(_settleOn(_selectedIndex));
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  // Where nothing else takes the touch, Flutter reports a plain tap as a drag
  // that barely moved, and a tap lets the slide finish.
  int _releaseTarget(double velocity) => _drag.isDeliberate
      ? TabSwipeRelease.settleOn(
          from: _selectedIndex,
          position: _drag.position,
          velocity: velocity,
          count: _count,
        )
      : _target;

  // Whatever cancels a slide, or heads elsewhere before a zero-length one
  // reports its end, decides what is selected next.
  Future<void> _settleOn(int index) async {
    _target = index;
    try {
      await _position
          .animateTo(
            index.toDouble(),
            duration: _slideDuration(),
            curve: AppMotion.standard,
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (index == _target) _select(index);
  }

  void _select(int index) {
    if (index == _selectedIndex) return;
    _selectedIndex = index;
    notifyListeners();
  }
}

enum _Touch { none, holding, dragging }
