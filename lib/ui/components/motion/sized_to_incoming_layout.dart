import 'package:material_ui/material_ui.dart';

/// [AnimatedSwitcher] layouts whose height is the incoming child's alone.
/// Outgoing children are positioned at their own height, pinned to one edge
/// and both sides, so an enclosing [AnimatedSize] can carry the height
/// change while they fade. The full width keeps a leaving child wide when
/// nothing replaces it.
abstract final class SizedToIncomingLayout {
  /// Pins outgoing children to the top, so content never shifts vertically.
  static Widget top(Widget? current, List<Widget> previous) =>
      _pinned(current, previous, atTop: true);

  /// Pins outgoing children to the bottom.
  static Widget bottom(Widget? current, List<Widget> previous) =>
      _pinned(current, previous, atTop: false);

  static Widget _pinned(
    Widget? current,
    List<Widget> previous, {
    required bool atTop,
  }) => SizedBox(
    width: double.infinity,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: atTop ? Alignment.topCenter : Alignment.bottomCenter,
      children: [
        for (final child in previous)
          atTop
              ? Positioned.fill(bottom: null, child: child)
              : Positioned.fill(top: null, child: child),
        ?current,
      ],
    ),
  );
}
