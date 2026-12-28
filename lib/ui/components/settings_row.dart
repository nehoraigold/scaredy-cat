import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/card_row_ink.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The shell of one setting, as a row in its section's card: a title,
/// optional help text and a [trailing] control. The whole row is the only
/// tap target, and screen readers hear it as one node.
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

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppSpacing.settingRowVertical,
  );

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: CardRowInk(
      onTap: onTap,
      child: Padding(
        padding: _padding,
        child: Row(
          spacing: AppSpacing.settingRowGap,
          children: [
            Expanded(child: _text(Theme.of(context).colorScheme)),
            trailing,
          ],
        ),
      ),
    ),
  );

  Widget _text(ColorScheme colors) {
    final helpText = this.helpText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.rowTextGap,
      children: [
        Text(
          title,
          style: AppContentTypography.settingTitle.copyWith(
            color: colors.onSurface,
          ),
        ),
        if (helpText != null)
          Text(
            helpText,
            style: AppContentTypography.settingHelp.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
