import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// One fact about a movie's scares inside a card: a large [value] over its
/// [label], heard as one node.
class StatCell extends StatelessWidget {
  const StatCell({required this.value, required this.label, super.key});

  final String value;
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
                value,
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

  /// The texts are a word or two, which would break mid-word at large text
  /// sizes in a narrow cell, so they shrink to fit instead.
  static Widget _fitted(Text text) =>
      FittedBox(fit: BoxFit.scaleDown, child: text);
}
