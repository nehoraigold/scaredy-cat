import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row_text.dart';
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
    this.showsPressedFill = true,
    super.key,
  });

  final String title;
  final String? helpText;
  final Widget trailing;

  /// Null makes a read-only row: no ink, no pressed state and no tap.
  final VoidCallback? onTap;

  /// Whether a press fills the row. False where the control itself shows the
  /// tap.
  final bool showsPressedFill;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppSpacing.settingRowVertical,
  );

  @override
  Widget build(BuildContext context) =>
      MergeSemantics(child: _tapTarget(_content()));

  Widget _tapTarget(Widget content) {
    final onTap = this.onTap;
    if (onTap == null) return content;
    if (showsPressedFill) return CardRowInk(onTap: onTap, child: content);
    return SilentTapTarget(onTap: onTap, builder: (_, _) => content);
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
