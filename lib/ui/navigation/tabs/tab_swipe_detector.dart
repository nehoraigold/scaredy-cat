import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Reports sideways drags on [child] toward the next tab, already flipped for
/// right-to-left text: the start and the moves, in dp, with the page width, and
/// the release in dp/s.
class TabSwipeDetector extends StatelessWidget {
  const TabSwipeDetector({
    required this.enabled,
    required this.onDown,
    required this.onStart,
    required this.onMove,
    required this.onRelease,
    required this.onLost,
    required this.onSystemCancel,
    required this.child,
    super.key,
  });

  /// False while swiping is off: no drag is reported at all.
  final bool enabled;
  final VoidCallback onDown;
  final void Function({required double pageWidth}) onStart;
  final void Function(double distance, {required double pageWidth}) onMove;
  final ValueChanged<double> onRelease;

  /// The touch went to a tap or a scroll before it became a swipe.
  final VoidCallback onLost;

  /// The system took the pointer mid-drag. The listener sees it before the
  /// recognizer turns it into an ordinary release.
  final VoidCallback onSystemCancel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerCancel: (_) => onSystemCancel(),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      // The tab bar is how screen readers switch tabs, so no scroll actions.
      excludeFromSemantics: true,
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragDown: enabled ? (_) => onDown() : null,
      onHorizontalDragStart: enabled
          ? (_) => onStart(pageWidth: context.size!.width)
          : null,
      onHorizontalDragUpdate: enabled
          ? (details) => _move(context, details)
          : null,
      onHorizontalDragEnd: enabled
          ? (details) =>
                onRelease(_towardNext(context, details.primaryVelocity ?? 0))
          : null,
      onHorizontalDragCancel: enabled ? onLost : null,
      child: child,
    ),
  );

  void _move(BuildContext context, DragUpdateDetails details) => onMove(
    _towardNext(context, details.primaryDelta ?? 0),
    pageWidth: context.size!.width,
  );

  // Moving the finger toward the start edge brings in the next page.
  static double _towardNext(BuildContext context, double delta) =>
      Directionality.of(context) == TextDirection.rtl ? delta : -delta;
}
