import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/components/jump_scares/stat_cell.dart';

/// A movie's scare counts as one card of three equal cells: total, major
/// and minor.
class ScareSummary extends StatelessWidget {
  const ScareSummary(this.tally, {super.key});

  static const totalLabel = 'Scares';

  final JumpScareTally tally;

  @override
  Widget build(BuildContext context) => DividedCard(
    axis: Axis.horizontal,
    children: [
      StatCell(value: '${tally.total}', label: totalLabel),
      StatCell(value: '${tally.major}', label: _labelOf(JumpScareType.major)),
      StatCell(value: '${tally.minor}', label: _labelOf(JumpScareType.minor)),
    ],
  );

  static String _labelOf(JumpScareType type) =>
      JumpScareTypeStyle.of(type).label;
}
