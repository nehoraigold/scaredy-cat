import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';

/// Calls [onHold] on a long press on [child], then tells the [HoldSlide] it
/// returned where that finger goes until it lifts.
class HoldSlideDetector extends StatefulWidget {
  const HoldSlideDetector({
    required this.onHold,
    required this.child,
    super.key,
  });

  final HoldStart onHold;
  final Widget child;

  @override
  State<HoldSlideDetector> createState() => _HoldSlideDetectorState();
}

class _HoldSlideDetectorState extends State<HoldSlideDetector> {
  HoldSlide? _slide;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onLongPressStart: (_) => _slide = widget.onHold(),
    onLongPressMoveUpdate: (move) => _slide?.moveTo(move.globalPosition),
    onLongPressEnd: (_) => _takeSlide()?.release(),
    onLongPressCancel: () => _takeSlide()?.cancel(),
    child: widget.child,
  );

  HoldSlide? _takeSlide() {
    final slide = _slide;
    _slide = null;
    return slide;
  }
}
