import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/back_swipe_release.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The iOS back swipe: a drag from the start edge of [child] walks [route]
/// back and pops it on release past halfway or after a fling. Apple
/// platforms only, as in every iOS app.
class EdgeSwipeBack extends StatefulWidget {
  const EdgeSwipeBack({required this.route, required this.child, super.key});

  final PredictiveBackRoute route;
  final Widget child;

  @override
  State<EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<EdgeSwipeBack> {
  late final _drag = HorizontalDragGestureRecognizer(debugOwner: this)
    ..onStart = _onStart
    ..onUpdate = _onUpdate
    ..onEnd = _onEnd
    ..onCancel = _onCancel;

  bool _isDragging = false;
  double _progress = 1;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isApplePlatform(context)) return widget.child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: _edgeWidth(context),
              height: double.infinity,
              child: Listener(
                onPointerDown: _onPointerDown,
                behavior: HitTestBehavior.translucent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static bool _isApplePlatform(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };

  // Wide enough to reach past a notch or rounded corner in landscape.
  static double _edgeWidth(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final inset = _isRtl(context) ? padding.right : padding.left;
    return max(inset, AppSizes.backSwipeEdge);
  }

  static bool _isRtl(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  void _onPointerDown(PointerDownEvent event) {
    if (widget.route.popGestureEnabled) _drag.addPointer(event);
  }

  void _onStart(DragStartDetails details) {
    if (!widget.route.popGestureEnabled) return;
    _isDragging = true;
    _progress = 1;
    widget.route.handleStartBackGesture(progress: _progress);
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    final towardEnd = _towardEnd(details.primaryDelta ?? 0);
    _progress = (_progress - towardEnd / _width).clamp(0.0, 1.0);
    widget.route.handleUpdateBackGestureProgress(progress: _progress);
  }

  void _onEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    final velocity = _towardEnd(details.primaryVelocity ?? 0) / _width;
    if (BackSwipeRelease.pops(progress: _progress, velocity: velocity)) {
      widget.route.handleCommitBackGesture();
    } else {
      widget.route.handleCancelBackGesture();
    }
  }

  void _onCancel() {
    if (!_isDragging) return;
    _isDragging = false;
    widget.route.handleCancelBackGesture();
  }

  double get _width => context.size!.width;

  double _towardEnd(double delta) => _isRtl(context) ? -delta : delta;
}
