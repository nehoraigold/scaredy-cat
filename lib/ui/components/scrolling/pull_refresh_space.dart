import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A sliver at the top of a scroll view that paints [child] in the gap a
/// pull opens, and takes [holdExtent] of layout space so the list stays
/// pushed down while it refreshes. Modeled on Cupertino's refresh sliver,
/// which can't be used because it vibrates when armed.
class PullRefreshSpace extends SingleChildRenderObjectWidget {
  const PullRefreshSpace({
    required this.holdExtent,
    required super.child,
    super.key,
  });

  final double holdExtent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPullRefreshSpace(holdExtent);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPullRefreshSpace).holdExtent = holdExtent;
}

class _RenderPullRefreshSpace extends RenderSliver
    with RenderObjectWithChildMixin<RenderBox> {
  _RenderPullRefreshSpace(this._holdExtent);

  double _holdExtent;
  set holdExtent(double value) {
    if (value == _holdExtent) return;
    _holdExtent = value;
    markNeedsLayout();
  }

  // The hold already offset in the scroll position.
  double _compensated = 0;

  // A growing hold appears while the list is overscrolled, so the scroll
  // offset absorbs it and nothing moves. A shrinking hold is the slide back,
  // so the list is left to move up with it.
  @override
  void performLayout() {
    if (_holdExtent > _compensated) {
      geometry = SliverGeometry(
        scrollOffsetCorrection: _holdExtent - _compensated,
      );
      _compensated = _holdExtent;
      return;
    }
    _compensated = _holdExtent;
    final overscroll = max(-constraints.overlap, 0.0);
    child!.layout(
      constraints.asBoxConstraints(maxExtent: _holdExtent + overscroll),
      parentUsesSize: true,
    );
    final isActive = overscroll > 0 || _holdExtent > 0;
    geometry = isActive ? _activeGeometry(overscroll) : SliverGeometry.zero;
  }

  SliverGeometry _activeGeometry(double overscroll) {
    final scrolled = constraints.scrollOffset;
    final painted = max(max(child!.size.height, _holdExtent) - scrolled, 0.0);
    return SliverGeometry(
      scrollExtent: _holdExtent,
      paintOrigin: -overscroll - scrolled,
      paintExtent: painted,
      maxPaintExtent: painted,
      layoutExtent: max(_holdExtent - scrolled, 0.0),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = child!;
    if (constraints.overlap < 0 || constraints.scrollOffset < box.size.height) {
      context.paintChild(box, offset);
    }
  }

  // The child always paints exactly between the paint origin and extent.
  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {}
}
