import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/scare_level.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/stat_cell.dart';
import 'package:scaredy_cat/ui/formatting/jump_scares/scare_level_label.dart';

/// A movie's rough scare level, shown in place of its exact counts.
class ScareLevelCard extends StatelessWidget {
  const ScareLevelCard(this.level, {super.key});

  static const label = 'Scare level';

  final ScareLevel level;

  @override
  Widget build(BuildContext context) {
    final value = ScareLevelLabel.of(level);
    return AppCard(
      child: Semantics(
        container: true,
        label: '$label: $value',
        excludeSemantics: true,
        child: StatCell(value: value, label: label),
      ),
    );
  }
}
