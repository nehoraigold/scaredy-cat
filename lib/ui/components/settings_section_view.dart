import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One Settings section: its heading, then its rows with small gaps.
class SettingsSectionView extends StatelessWidget {
  const SettingsSectionView({
    required this.title,
    required this.rows,
    super.key,
  });

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeading(title),
      for (final row in rows) ...[const SizedBox(height: AppSpacing.sm), row],
    ],
  );
}
