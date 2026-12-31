import 'package:flutter/gestures.dart';

/// Every finger on the screen, so a gesture that takes over can cancel all
/// but its own. Ignoring touches from then on isn't enough: a finger already
/// on a button would still press it when it lifts.
final class OtherTouches {
  OtherTouches() {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_track);
  }

  final _down = <int>{};

  void cancelAllBut(int? pointer) => _down
      .where((other) => other != pointer)
      .forEach(GestureBinding.instance.cancelPointer);

  void dispose() =>
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_track);

  void _track(PointerEvent event) {
    if (event is PointerDownEvent) _down.add(event.pointer);
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _down.remove(event.pointer);
    }
  }
}
