import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/expandable_card_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A section of the Movie page in one card, whose [body] opens and closes
/// under its [heading] without scrolling the page.
class ExpandableSectionCard extends StatelessWidget {
  const ExpandableSectionCard({
    required this.heading,
    required this.startsOpen,
    required this.body,
    super.key,
  });

  final String heading;

  /// Read once, when the card is first built.
  final bool startsOpen;
  final Widget body;

  @override
  Widget build(BuildContext context) => AppCard(
    child: ExpandableCardRow(
      semanticsLabel: heading,
      isHeading: true,
      startsOpen: startsOpen,
      revealsWhenOpened: false,
      header: _header,
      body: body,
    ),
  );

  // The vertical padding shows only at large text, when the heading wraps.
  static const _headerPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.rowStart,
    vertical: AppSpacing.sm,
  );

  Widget _header(Widget chevron) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.scareRowHeight),
    child: Padding(
      padding: _headerPadding,
      child: Row(
        spacing: AppSpacing.scareRowGap,
        children: [
          Expanded(child: SectionHeading(heading)),
          chevron,
        ],
      ),
    ),
  );
}
