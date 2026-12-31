import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/cell_pill.dart';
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
    builder: (_, cell, _) =>
        CellPill(cell: cell, count: count, decoration: decoration),
  );
}
