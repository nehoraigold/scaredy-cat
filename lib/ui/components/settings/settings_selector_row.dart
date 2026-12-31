import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row_text.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A setting with more than two choices, as a row in its section's card:
/// its title and optional help text over a full-width [ChoiceSelector]. The
/// row itself takes no taps: the selector's options are its only targets.
class SettingsSelectorRow extends StatelessWidget {
  const SettingsSelectorRow({
    required this.title,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.helpText,
    super.key,
  });

  /// Also the name screen readers hear for the selector.
  final String title;
  final String? helpText;
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppSpacing.selectorRowVertical,
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: _padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.selectorRowGap,
      children: [
        MergeSemantics(
          child: SettingsRowText(title: title, helpText: helpText),
        ),
        ChoiceSelector(
          semanticLabel: title,
          labels: labels,
          selectedIndex: selectedIndex,
          onSelected: onSelected,
        ),
      ],
    ),
  );
}
