import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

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
      _StatCell(count: tally.total, label: totalLabel),
      _StatCell(count: tally.major, label: _labelOf(JumpScareType.major)),
      _StatCell(count: tally.minor, label: _labelOf(JumpScareType.minor)),
    ],
  );

  static String _labelOf(JumpScareType type) =>
      JumpScareTypeStyle.of(type).label;
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.statVertical),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.statGap,
          children: [
            _fitted(
              Text(
                '$count',
                style: AppTypography.statNumber.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
            _fitted(
              Text(
                label,
                style: AppContentTypography.statLabel.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Each text is one word, which would break mid-word at large text sizes
  /// in a third of a phone's width, so it shrinks to fit instead.
  static Widget _fitted(Text text) =>
      FittedBox(fit: BoxFit.scaleDown, child: text);
}
