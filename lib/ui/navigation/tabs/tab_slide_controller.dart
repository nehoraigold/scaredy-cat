import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_drag.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Moves between the tabs: the only thing that changes the tab [position],
/// which the pill follows, the [pagesPosition], and the [selectedIndex]. A tab
/// tap selects at once; a swipe selects when it settles.
class TabSlideController extends ChangeNotifier {
  TabSlideController({
    required TickerProvider vsync,
    required int count,
    required this._slideDuration,
  }) : _count = count,
       _pages = AnimationController(
         vsync: vsync,
         value: 0,
         // Room past each end for a drag to pull the pages into.
         lowerBound: -1,
         upperBound: count.toDouble(),
       );

  final int _count;

  // Zero under reduce motion. Asked for each slide, as it can change.
  final Duration Function() _slideDuration;
  final AnimationController _pages;

  int _selectedIndex = 0;

  // The tab the last slide headed for. It differs from the selected tab while
  // a swipe settles.
  int _target = 0;

  _Touch _touch = _Touch.none;

  // The last drag, under way while the touch is dragging.
  late TabDrag _drag;

  /// The tab position, in tabs: whole at rest, fractional while moving, and
  /// never past the first or last tab.
  late final Animation<double> position = _pages.drive(
    Animatable.fromCallback((pages) => pages.clamp(0.0, _count - 1.0)),
  );

  /// The same, or a little past an end while the pages are pulled there.
  Animation<double> get pagesPosition => _pages;

  /// The selected tab. Listeners hear only when it changes.
  int get selectedIndex => _selectedIndex;

  /// Selects tab [index] and slides to it from wherever the pages are, even
  /// from under a finger.
  void slideTo(int index) {
    if (index == _target && _pages.isAnimating) return;
    _touch = _Touch.none;
    _select(index);
    unawaited(_settleOn(index));
  }

  /// Selects tab [index] and shows it at once.
  void cutTo(int index) {
    _touch = _Touch.none;
    _target = index;
    _pages.value = index.toDouble();
    _select(index);
  }

  /// A touch grabs a slide under way where it is.
  void hold() {
    if (!_pages.isAnimating) return;
    _pages.stop();
    _touch = _Touch.holding;
  }

  /// The touch that held a slide became a tap or a scroll, so the slide ends
  /// where it was going.
  void resume() {
    if (_touch != _Touch.holding) return;
    _touch = _Touch.none;
    unawaited(_settleOn(_target));
  }

  /// A finger starts to drag pages [pageWidth] dp wide from where they are.
  void startDrag({required double pageWidth}) {
    _pages.stop();
    _touch = _Touch.dragging;
    _drag = TabDrag(from: _pages.value, count: _count, pageWidth: pageWidth);
  }

  /// Carries pages [pageWidth] dp wide by [distance] dp toward higher indexes.
  /// Under reduce motion the drag is only measured, so nothing follows the
  /// finger and the release cuts.
  void dragBy(double distance, {required double pageWidth}) {
    if (_touch != _Touch.dragging) return;
    _drag.moveBy(distance, pageWidth: pageWidth);
    if (_slideDuration() != Duration.zero) _pages.value = _drag.pagesPosition;
  }

  /// Lets go of the drag at [velocity] dp/s toward higher indexes.
  void release(double velocity) {
    if (_touch != _Touch.dragging) return;
    _touch = _Touch.none;
    final tab = _drag.releaseTarget(from: _selectedIndex, velocity: velocity);
    // Where nothing else takes the touch, Flutter reports a plain tap as a
    // drag that barely moved, and a tap lets the slide finish.
    unawaited(_settleOn(tab ?? _target));
  }

  /// The system took the drag, which never chose a tab.
  void cancelDrag() {
    if (_touch != _Touch.dragging) return;
    _touch = _Touch.none;
    unawaited(_settleOn(_selectedIndex));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  // Whatever cancels a slide, or heads elsewhere before a zero-length one
  // reports its end, decides what is selected next.
  Future<void> _settleOn(int index) async {
    _target = index;
    try {
      await _pages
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
