import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';

/// A read-only fact in a Settings card: its [title] and, end-aligned, its
/// [value]. It has no tap target, and screen readers hear one node, the
/// title then the value.
class SettingsInfoRow extends StatelessWidget {
  const SettingsInfoRow({required this.title, required this.value, super.key});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => SettingsRow(
    title: title,
    onTap: null,
    // Flexible beside the title's Expanded at equal flex caps the value at
    // half the row's free width, so a long value wraps instead of crowding
    // out the title. Align keeps a short value at the row's end.
    trailing: Flexible(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: AppContentTypography.settingHelp.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );
}
