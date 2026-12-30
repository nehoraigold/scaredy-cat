import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tab_page_stack.dart';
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

  // Where the finger has carried the pages, in pages.
  double _dragged = 0;

  AnimationController get _position => widget.position;

  @override
  void didUpdateWidget(SwipeableTabPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _isSwiping = false;
      _isDragging = false;
    } else if (!widget.canSwipe && _isDragging) {
      _isDragging = false;
      unawaited(_settle(widget.selectedIndex));
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    // The tab bar is how screen readers switch tabs, so no scroll actions.
    excludeFromSemantics: true,
    dragStartBehavior: DragStartBehavior.down,
    onHorizontalDragStart: widget.canSwipe ? _onStart : null,
    onHorizontalDragUpdate: widget.canSwipe ? _onUpdate : null,
    onHorizontalDragEnd: widget.canSwipe ? _onEnd : null,
    onHorizontalDragCancel: widget.canSwipe ? _onCancel : null,
    // One builder whether swiping or not, so the pages are never remounted.
    child: AnimatedBuilder(
      animation: _position,
      builder: (_, _) => TabPageStack(
        pages: widget.pages,
        shown: _isSwiping ? _position.value : widget.selectedIndex.toDouble(),
      ),
    ),
  );

  // A settle under way is grabbed where it is. Under reduce motion nothing
  // follows the finger: the drag is only measured, and the release cuts.
  void _onStart(DragStartDetails details) {
    _position.stop();
    _isDragging = true;
    _dragged = _isSwiping ? _position.value : widget.selectedIndex.toDouble();
    if (AppMotion.isReduced(context)) return;
    _position.value = _dragged;
    setState(() => _isSwiping = true);
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    final moved = _towardNext(details.primaryDelta ?? 0) / _width;
    _dragged = (_dragged + moved).clamp(0.0, widget.pages.length - 1.0);
    if (_isSwiping) _position.value = _dragged;
  }

  void _onEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    final target = TabSwipeRelease.settleOn(
      from: widget.selectedIndex,
      position: _dragged,
      velocity: _towardNext(details.primaryVelocity ?? 0),
      count: widget.pages.length,
    );
    unawaited(_settle(target));
  }

  void _onCancel() {
    if (!_isDragging) return;
    _isDragging = false;
    unawaited(_settle(widget.selectedIndex));
  }

  // A new touch, a tab tap or the shell going away cancels the settle, and
  // whatever cancelled it decides what shows next.
  Future<void> _settle(int target) async {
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

  double get _width => context.size!.width;

  // Moving the finger toward the start edge brings in the next page.
  double _towardNext(double delta) =>
      Directionality.of(context) == TextDirection.rtl ? delta : -delta;
}
