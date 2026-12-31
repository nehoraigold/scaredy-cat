import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/card_hairline.dart';
import 'package:scaredy_cat/ui/components/expandable_card_row.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A movie's jump scares in time order, in one card that opens and closes
/// under its "Jump scares" heading without scrolling the page.
class ScareListCard extends StatelessWidget {
  const ScareListCard(
    this.jumpScares, {
    required this.showsTimes,
    required this.startsOpen,
    super.key,
  });

  static const heading = 'Jump scares';

  final List<JumpScare> jumpScares;
  final bool showsTimes;

  /// Read once, when the card is first built.
  final bool startsOpen;

  @override
  Widget build(BuildContext context) => AppCard(
    child: ExpandableCardRow(
      semanticsLabel: heading,
      isHeading: true,
      startsOpen: startsOpen,
      revealsWhenOpened: false,
      header: _header,
      body: _rows(),
    ),
  );

  // The vertical padding shows only at large text, when the heading wraps.
  static const _headerPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.rowStart,
    vertical: AppSpacing.sm,
  );

  static Widget _header(Widget chevron) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.scareRowHeight),
    child: Padding(
      padding: _headerPadding,
      child: Row(
        spacing: AppSpacing.scareRowGap,
        children: [
          const Expanded(child: SectionHeading(heading)),
          chevron,
        ],
      ),
    ),
  );

  Widget _rows() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final jumpScare in JumpScareSchedule(jumpScares).inTimeOrder) ...[
        const CardHairline(),
        JumpScareTile(jumpScare, showsTime: showsTimes),
      ],
    ],
  );
}
