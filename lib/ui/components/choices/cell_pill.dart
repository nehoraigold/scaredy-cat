import 'package:material_ui/material_ui.dart';

/// The selection pill behind a row of [count] equal cells, placed at [cell],
/// which may be fractional while the pill is between two cells.
class CellPill extends StatelessWidget {
  const CellPill({
    required this.cell,
    required this.count,
    required this.decoration,
    super.key,
  });

  final double cell;
  final int count;
  final BoxDecoration decoration;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
    delegate: _CellLayout(
      cell: cell,
      count: count,
      textDirection: Directionality.of(context),
    ),
    // Clipped to its box as Material clips Ink, so its antialiased edges
    // match the pill each tab used to paint for itself.
    child: ClipRect(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(decoration: decoration),
    ),
  );
}

// Sizes and places the pill with the same arithmetic as a Row of equal
// Expanded cells, so at rest it covers its cell to the last bit.
class _CellLayout extends SingleChildLayoutDelegate {
  const _CellLayout({
    required this.cell,
    required this.count,
    required this.textDirection,
  });

  final double cell;
  final int count;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(
        Size(constraints.maxWidth / count, constraints.maxHeight),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final start = childSize.width * cell;
    return Offset(switch (textDirection) {
      TextDirection.ltr => start,
      TextDirection.rtl => size.width - start - childSize.width,
    }, 0);
  }

  @override
  bool shouldRelayout(_CellLayout oldDelegate) =>
      cell != oldDelegate.cell ||
      count != oldDelegate.count ||
      textDirection != oldDelegate.textDirection;
}
