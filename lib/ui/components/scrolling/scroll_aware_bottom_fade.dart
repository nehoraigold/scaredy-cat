import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/scrolling/content_below_builder.dart';

/// Lays [child], a scroll view, under a [BottomFade.barArea] that follows
/// how much of it is still below the screen: full while there's plenty,
/// none over the content once its end is in view.
class ScrollAwareBottomFade extends StatelessWidget {
  const ScrollAwareBottomFade({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ContentBelowBuilder(
    overlay: (contentBelow) => BottomFade.barArea(contentBelow: contentBelow),
    child: child,
  );
}
