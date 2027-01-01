import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';

/// Calls [onPress] as soon as a finger touches [child], then tells the
/// [HoldSlide] it returned where that finger is until it lifts. A finger that
/// gets null is left to [child].
class PressSlideDetector extends StatelessWidget {
  const PressSlideDetector({
    required this.onPress,
    required this.child,
    super.key,
  });

  final HoldStart onPress;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    excludeFromSemantics: true,
    gestures: {
      _PressSlideRecognizer:
          GestureRecognizerFactoryWithHandlers<_PressSlideRecognizer>(
            () => _PressSlideRecognizer(debugOwner: this),
            (recognizer) => recognizer.onPress = onPress,
          ),
    },
    child: child,
  );
}

class _PressSlideRecognizer extends OneSequenceGestureRecognizer {
  _PressSlideRecognizer({super.debugOwner})
    : super(allowedButtonsFilter: _isPrimary);

  late HoldStart onPress;
  HoldSlide? _slide;

  static bool _isPrimary(int buttons) => buttons == kPrimaryButton;

  // Wins at once: otherwise a slide shorter than the touch slop would also be
  // a tap on whatever was first pressed.
  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_slide != null) return;
    final slide = onPress();
    if (slide == null) return;
    _slide = slide;
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
    slide.moveTo(event.position);
  }

  @override
  void handleEvent(PointerEvent event) {
    switch (event) {
      case PointerMoveEvent():
        _slide?.moveTo(event.position);
      case PointerUpEvent():
        _takeSlide()?.release();
      case PointerCancelEvent():
        _takeSlide()?.cancel();
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  HoldSlide? _takeSlide() {
    final slide = _slide;
    _slide = null;
    return slide;
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'press slide';
}
