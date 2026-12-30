import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tab_page_stack.dart';
import 'package:scaredy_cat/ui/navigation/tab_swipe_detector.dart';
import 'package:scaredy_cat/ui/navigation/tab_swipe_release.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The tab pages, swiped sideways with the finger. At rest the page at
/// [selectedIndex] fills the box, so a tab tap cuts the content at once.
/// While a swipe moves or settles, the pages follow [position], and a
/// settled swipe reports its tab through [onSettled].
class SwipeableTabPages extends StatefulWidget {
  const SwipeableTabPages({
    required this.pages,
    required this.selectedIndex,
    required this.position,
    required this.onSettled,
    required this.canSwipe,
    super.key,
  });

  final List<Widget> pages;
  final int selectedIndex;

  /// The tab position, in pages, bounded to the first and last page.
  final AnimationController position;
  final ValueChanged<int> onSettled;

  /// False while swiping is off, such as while searching.
  final bool canSwipe;

  @override
  State<SwipeableTabPages> createState() => _SwipeableTabPagesState();
}

class _SwipeableTabPagesState extends State<SwipeableTabPages> {
  bool _isSwiping = false;
  bool _isDragging = false;
  bool _isHeld = false;

  // Where the finger has carried the pages, in pages, and the tab the last
  // settle headed for.
  double _dragged = 0;
  int _settleTarget = 0;

  AnimationController get _position => widget.position;

  @override
  void didUpdateWidget(SwipeableTabPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _isSwiping = _isDragging = _isHeld = false;
    } else if (!widget.canSwipe && (_isDragging || _isHeld)) {
      _isDragging = _isHeld = false;
      unawaited(_settle(widget.selectedIndex));
    }
  }

  @override
  Widget build(BuildContext context) => TabSwipeDetector(
    enabled: widget.canSwipe,
    onDown: _onDown,
    onStart: _onStart,
    onMove: _onMove,
    onRelease: _onRelease,
    onLost: _onLost,
    onSystemCancel: _onSystemCancel,
    // One builder whether swiping or not, so pages are never remounted.
    child: AnimatedBuilder(
      animation: _position,
      builder: (_, _) => TabPageStack(
        pages: widget.pages,
        shown: _isSwiping ? _position.value : widget.selectedIndex.toDouble(),
      ),
    ),
  );

  // A touch grabs a settle under way where it is.
  void _onDown() {
    if (!_isSwiping || !_position.isAnimating) return;
    _position.stop();
    _isHeld = true;
  }

  // Under reduce motion nothing follows the finger: the drag is only
  // measured, and the release cuts.
  void _onStart() {
    _position.stop();
    _isHeld = false;
    _isDragging = true;
    _dragged = _isSwiping ? _position.value : widget.selectedIndex.toDouble();
    if (AppMotion.isReduced(context)) return;
    _position.value = _dragged;
    setState(() => _isSwiping = true);
  }

  void _onMove(double pages) {
    if (!_isDragging) return;
    _dragged = (_dragged + pages).clamp(0.0, widget.pages.length - 1.0);
    if (_isSwiping) _position.value = _dragged;
  }

  void _onRelease(double velocity) {
    if (!_isDragging) return;
    _isDragging = false;
    final target = TabSwipeRelease.settleOn(
      from: widget.selectedIndex,
      position: _dragged,
      velocity: velocity,
      count: widget.pages.length,
    );
    unawaited(_settle(target));
  }

  // A touch that held a settle, then became a tap or a scroll, lets it end.
  void _onLost() {
    if (!_isHeld) return;
    _isHeld = false;
    unawaited(_settle(_settleTarget));
  }

  // A drag the system cancelled never chose a tab.
  void _onSystemCancel() {
    if (!_isDragging) return;
    _isDragging = false;
    unawaited(_settle(widget.selectedIndex));
  }

  // A new touch, a tab tap or the shell going away cancels the settle, and
  // whatever cancelled it decides what shows next.
  Future<void> _settle(int target) async {
    _settleTarget = target;
    try {
      await _position
          .animateTo(
            target.toDouble(),
            duration: AppMotion.duration(context, AppMotion.move),
            curve: AppMotion.standard,
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || _isDragging) return;
    setState(() => _isSwiping = false);
    widget.onSettled(target);
  }
}
