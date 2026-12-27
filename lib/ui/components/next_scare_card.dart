import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The upcoming jump scare while the timer runs: its intensity in a card and
/// its description under it, each only when [visibility] allows. Screen
/// readers hear it as one node.
class NextScareCard extends StatelessWidget {
  const NextScareCard({
    required this.scare,
    required this.visibility,
    super.key,
  });

  final JumpScare scare;
  final ScareVisibility visibility;

  static String intensityText(JumpScare scare) =>
      '${JumpScareTypeStyle.of(scare.type).label} scare';

  static String semanticsLabel(JumpScare scare, ScareVisibility visibility) {
    final type = JumpScareTypeStyle.of(scare.type).label.toLowerCase();
    final parts = [
      if (visibility.intensity) 'Next scare: $type' else 'Next scare',
      if (visibility.description) scare.description,
    ];
    return parts.join('. ');
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticsLabel(scare, visibility),
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        if (visibility.intensity) _IntensityChip(scare),
        if (visibility.description)
          Text(
            scare.description,
            textAlign: TextAlign.center,
            style: AppTypography.muted(Theme.of(context)),
          ),
      ],
    ),
  );
}

class _IntensityChip extends StatelessWidget {
  const _IntensityChip(this.scare);

  final JumpScare scare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = JumpScareTypeStyle.of(scare.type);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Icon(style.icon, color: style.color(theme.colorScheme)),
            Flexible(
              child: Text(
                NextScareCard.intensityText(scare),
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
