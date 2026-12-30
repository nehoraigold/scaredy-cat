import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/settings_row_text.dart';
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

  /// Null makes a read-only row: no ink, no pressed state and no tap.
  final VoidCallback? onTap;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppSpacing.settingRowVertical,
  );

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final content = _content();
    return MergeSemantics(
      child: onTap == null ? content : CardRowInk(onTap: onTap, child: content),
    );
  }

  Widget _content() => Padding(
    padding: _padding,
    child: Row(
      spacing: AppSpacing.settingRowGap,
      children: [
        Expanded(
          child: SettingsRowText(title: title, helpText: helpText),
        ),
        trailing,
      ],
    ),
  );
}
