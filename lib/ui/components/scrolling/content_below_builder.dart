import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_extents_builder.dart';

/// Lays what [overlay] builds over [child], a scroll view. [overlay] gets how
/// much of the content is still below the view, 0 once its end shows.
class ContentBelowBuilder extends StatelessWidget {
  const ContentBelowBuilder({
    required this.overlay,
    required this.child,
    super.key,
  });

  final Widget Function(double contentBelow) overlay;
  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollExtentsBuilder(
    builder: (_, contentBelow, child) =>
        Stack(fit: StackFit.expand, children: [child, overlay(contentBelow)]),
    child: child,
  );
}
