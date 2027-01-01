import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/cards/expandable_card_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/fix_check.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/fix_checks.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_layout.dart';

/// The "Things to check" heading over one card of closed rows, each opening
/// its help lines.
class ThingsToCheck extends StatelessWidget {
  const ThingsToCheck(this.destination, {super.key});

  final WarningDestination destination;

  static const heading = 'Things to check';

  static const _headingPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.headingInset,
    top: AppSpacing.headingTop,
    bottom: AppSpacing.headingBottom,
  );

  static const _titlePadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.settingRowSide,
    vertical: AppWarningTestLayout.fixRowVertical,
  );

  static const _linesPadding = EdgeInsets.fromLTRB(
    AppSpacing.settingRowSide,
    0,
    AppSpacing.settingRowSide,
    AppSpacing.md,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Its own node, so the step's live region isn't heard as a heading.
      Padding(
        padding: _headingPadding,
        child: Semantics(container: true, child: const SectionHeading(heading)),
      ),
      DividedCard(
        children: [
          for (final check in FixChecks.of(destination)) _row(context, check),
        ],
      ),
    ],
  );

  Widget _row(BuildContext context, FixCheck check) => ExpandableCardRow(
    semanticsLabel: check.title,
    header: (chevron) => _header(check.title, chevron),
    body: Padding(padding: _linesPadding, child: _lines(context, check.lines)),
  );

  Widget _header(String title, Widget chevron) => ConstrainedBox(
    constraints: const BoxConstraints(
      minHeight: AppWarningTestLayout.fixRowHeight,
    ),
    child: Padding(
      padding: _titlePadding,
      child: Row(
        spacing: AppSpacing.settingRowGap,
        children: [
          Expanded(child: _title(title)),
          chevron,
        ],
      ),
    ),
  );

  Widget _title(String title) => Builder(
    builder: (context) => Text(
      title,
      style: AppContentTypography.settingTitle.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );

  static Widget _lines(BuildContext context, List<String> lines) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppWarningTestLayout.fixLineGap,
    children: [
      for (final line in lines)
        Text(
          line,
          style: AppContentTypography.statusMessage.copyWith(
            color: AppLook.of(context).surface.testDetail,
          ),
        ),
    ],
  );
}
