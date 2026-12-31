import 'package:material_ui/material_ui.dart';

/// Tells the widgets below whether the on-screen keyboard is up. It belongs
/// above the `Scaffold`, which hides the keyboard's inset from its body.
class KeyboardVisibility extends StatelessWidget {
  const KeyboardVisibility({required this.child, super.key});

  final Widget child;

  /// Whether the keyboard takes any space; false with no [KeyboardVisibility]
  /// above. Rebuilds [context] only when the answer changes.
  static bool isUpOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_KeyboardVisibilityScope>()
          ?.isUp ??
      false;

  @override
  Widget build(BuildContext context) => _KeyboardVisibilityScope(
    isUp: MediaQuery.viewInsetsOf(context).bottom > 0,
    child: child,
  );
}

class _KeyboardVisibilityScope extends InheritedWidget {
  const _KeyboardVisibilityScope({required this.isUp, required super.child});

  final bool isUp;

  @override
  bool updateShouldNotify(_KeyboardVisibilityScope oldWidget) =>
      isUp != oldWidget.isUp;
}
