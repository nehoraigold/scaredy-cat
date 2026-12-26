import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The shell of one setting: a card with a title, optional help text and a
/// [trailing] control. The whole row is the tap target, and screen readers
/// hear it as one node.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.title,
    required this.trailing,
    required this.onTap,
    this.helpText,
    super.key,
  });

  final String title;
  final String? helpText;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final helpText = this.helpText;
    return MergeSemantics(
      child: ListTile(
        onTap: onTap,
        minTileHeight: AppSizes.settingsRowHeight,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        tileColor: theme.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: Text(title, style: theme.textTheme.titleLarge),
        subtitle: helpText == null ? null : _helpText(theme, helpText),
        trailing: trailing,
      ),
    );
  }

  Widget _helpText(ThemeData theme, String helpText) => Text(
    helpText,
    style: theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );
}
