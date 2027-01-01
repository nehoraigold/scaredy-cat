import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/card_hairline.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';

/// The sliver form of a vertical `DividedCard`: one [AppCard] look holding
/// [itemCount] rows that are built only when they scroll into view, with a
/// hairline [dividerIndent] in from the start edge between each pair.
///
/// The card's gradient and shadow span the whole sliver, so it reads as one
/// card. Only the first and last rows are clipped to its corners, which
/// keeps a pressed fill inside them without clipping every row.
class DividedSliverCard extends StatelessWidget {
  const DividedSliverCard({
    required this.itemCount,
    required this.itemBuilder,
    this.dividerIndent = 0,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) => DecoratedSliver(
    decoration: BoxDecoration(
      gradient: AppCard.gradientOf(context),
      borderRadius: AppCard.borderRadius,
      boxShadow: AppCard.depthOf(context).shadow,
    ),
    sliver: SliverList.builder(itemCount: itemCount, itemBuilder: _item),
  );

  Widget _item(BuildContext context, int index) {
    final row = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (index > 0) CardHairline(indent: dividerIndent),
        itemBuilder(context, index),
      ],
    );
    final corners = _cornersOf(index);
    if (corners == BorderRadius.zero) return row;
    return ClipRRect(
      borderRadius: corners,
      child: index == 0 ? _highlighted(context, row, corners) : row,
    );
  }

  Widget _highlighted(BuildContext context, Widget row, BorderRadius corners) =>
      CustomPaint(
        foregroundPainter: TopEdgeHighlightPainter(
          borderRadius: corners,
          color: AppCard.depthOf(context).highlight,
        ),
        child: row,
      );

  BorderRadius _cornersOf(int index) {
    final card = AppCard.borderRadius;
    final isFirst = index == 0;
    final isLast = index == itemCount - 1;
    return BorderRadius.only(
      topLeft: isFirst ? card.topLeft : Radius.zero,
      topRight: isFirst ? card.topRight : Radius.zero,
      bottomLeft: isLast ? card.bottomLeft : Radius.zero,
      bottomRight: isLast ? card.bottomRight : Radius.zero,
    );
  }
}
