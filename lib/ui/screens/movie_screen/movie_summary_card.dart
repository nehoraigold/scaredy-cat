import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/card_hairline.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_edge_fade.dart';
import 'package:scaredy_cat/ui/components/text/text_lines_height.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/expandable_section_card.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_movie_summary_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// What a movie is about, in one card that opens and closes under its
/// "Summary" heading. It starts closed, and long text scrolls inside it.
class MovieSummaryCard extends StatelessWidget {
  const MovieSummaryCard(this.description, {super.key});

  static const heading = 'Summary';

  final String description;

  @override
  Widget build(BuildContext context) => ExpandableSectionCard(
    heading: heading,
    startsOpen: false,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CardHairline(),
        Padding(padding: _textPadding, child: _DescriptionBox(description)),
      ],
    ),
  );

  static const _textPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.rowStart,
    vertical: AppSpacing.md,
  );
}

class _DescriptionBox extends StatelessWidget {
  const _DescriptionBox(this.description);

  final String description;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: _heightOf(context, AppMovieSummaryLayout.visibleLines),
    ),
    child: ScrollEdgeFade(
      extent: _heightOf(context, 1),
      child: _withoutScrollbar(context, _scrollingText(context)),
    ),
  );

  static double _heightOf(BuildContext context, int lines) => textLinesHeight(
    context,
    AppContentTypography.movieDescription,
    lines: lines,
  );

  static Widget _withoutScrollbar(BuildContext context, Widget child) =>
      ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      );

  // Not primary, so it never shares the page's position, and text that fits
  // leaves swipes to the page.
  Widget _scrollingText(BuildContext context) => SingleChildScrollView(
    primary: false,
    child: Text(
      description,
      style: AppContentTypography.movieDescription.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
