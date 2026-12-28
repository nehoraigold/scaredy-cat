import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A Settings row's title over its optional help text.
class SettingsRowText extends StatelessWidget {
  const SettingsRowText({required this.title, this.helpText, super.key});

  final String title;
  final String? helpText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
