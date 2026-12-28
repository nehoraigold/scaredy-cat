import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The selection pill behind a row of equal cells: it fills one of [count]
/// cells and moves to the cell at [selectedIndex], retargeting from wherever
/// it is.
///
/// Each move slides or cuts by the reduce-motion value in force after the
/// selection changed, so a choice that itself changes reduce motion moves
/// the pill under the setting being chosen.
class SlidingPill extends StatelessWidget {
  const SlidingPill({
    required this.selectedIndex,
    required this.count,
    required this.decoration,
    super.key,
  });

  final int selectedIndex;
  final int count;
  final BoxDecoration decoration;

  // A choice applies before the frame that rebuilds the pill, so this reads
  // the value being chosen. A move takes its duration when it starts, so a
  // later change of reduce motion never alters a slide under way.
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: selectedIndex.toDouble()),
    duration: AppMotion.duration(context, AppMotion.move),
    curve: AppMotion.standard,
    builder: (_, cell, pill) => CustomSingleChildLayout(
      delegate: _CellLayout(
        cell: cell,
        count: count,
        textDirection: Directionality.of(context),
      ),
      child: pill,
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
