import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/ui/components/timer/other_touches.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/ring_turns.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// Lets the viewer hold the dot of the timer ring inside [child] and drag it
/// round the ring. Only a press that starts on the dot and stays still for
/// [AppMotion.dotHold] grabs it, and every other finger is cancelled then.
/// The dot moves by the finger's change in angle, so it never jumps to it.
class TimerDotDrag extends StatefulWidget {
  const TimerDotDrag({
    required this.ring,
    required this.progress,
    required this.onGrab,
    required this.onTurn,
    required this.onRelease,
    required this.onCancel,
    required this.child,
    super.key,
  });

  /// The ring's square box, in [child]'s coordinates.
  final Rect ring;

  /// Where the dot is, from 0 to 1. Null when it can't be grabbed.
  final double? progress;

  final VoidCallback onGrab;

  /// Called with how far the finger went round: 1 is a whole turn clockwise.
  /// Also called before a grab.
  final ValueChanged<double> onTurn;
  final VoidCallback onRelease;

  /// Called when a hold can't end in a release, even after this widget is
  /// gone, and also when there was no grab.
  final VoidCallback onCancel;

  final Widget child;

  @override
  State<TimerDotDrag> createState() => _TimerDotDragState();
}

class _TimerDotDragState extends State<TimerDotDrag> {
  final _touches = OtherTouches();

  late final _hold =
      LongPressGestureRecognizer(duration: AppMotion.dotHold, debugOwner: this)
        ..gestureSettings = const DeviceGestureSettings(
          touchSlop: AppTimerLayout.knobSlop,
        )
        ..onLongPressStart = ((_) => _grab())
        ..onLongPressEnd = ((_) => widget.onRelease())
        ..onLongPressCancel = (() => widget.onCancel());

  /// Relative to the ring's center.
  var _finger = Offset.zero;

  // Deferred, because listeners can't rebuild while the tree is torn down.
  @override
  void dispose() {
    _hold.dispose();
    _touches.dispose();
    scheduleMicrotask(widget.onCancel);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _onPointerDown,
    onPointerMove: _onPointerMove,
    child: widget.child,
  );

  void _grab() {
    _touches.cancelAllBut(_hold.primaryPointer);
    widget.onGrab();
  }

  void _onPointerDown(PointerDownEvent event) {
    final progress = widget.progress;
    if (progress == null || !_isOnDot(event.localPosition, progress)) return;
    _hold.addPointer(event);
    if (event.pointer == _hold.primaryPointer) {
      _finger = event.localPosition - widget.ring.center;
    }
  }

  // Also follows the finger before the grab, so the drift allowed then never
  // moves the time.
  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _hold.primaryPointer) return;
    final finger = event.localPosition - widget.ring.center;
    widget.onTurn(RingTurns.between(_finger, finger));
    _finger = finger;
  }

  // Kept whole on a small screen, where the dot at 12 o'clock is closer to
  // the top edge than the grab circle's radius.
  bool _isOnDot(Offset position, double progress) {
    const radius = AppTimerLayout.knobTarget / 2;
    final circle = RingGeometry.timer.circleIn(widget.ring);
    final dot = RingGeometry.pointOn(circle, progress);
    final target = Offset(dot.dx, max(dot.dy, radius));
    return (position - target).distance <= radius;
  }
}
