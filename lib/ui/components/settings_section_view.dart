import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One Settings section: its heading, then its rows in one card with a
/// full-width hairline between each pair.
///
/// The section owns each row's minimum height, because only it knows which
/// rows follow a hairline: the mockup's rows count the line above them in
/// their height, as border-box CSS does.
class SettingsSectionView extends StatelessWidget {
  const SettingsSectionView({
    required this.title,
    required this.rows,
    super.key,
  });

  final String title;
  final List<Widget> rows;

  static const _headingPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.headingInset,
    top: AppSpacing.headingTop,
    bottom: AppSpacing.headingBottom,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(padding: _headingPadding, child: SectionHeading(title)),
      if (rows.isNotEmpty)
        DividedCard(
          children: [
            for (final (index, row) in rows.indexed) _sized(index, row),
          ],
        ),
    ],
  );

  static Widget _sized(int index, Widget row) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: index == 0
          ? AppSizes.settingRowHeight
          : AppSizes.settingRowHeight - AppSizes.hairline,
    ),
    child: row,
  );
}
