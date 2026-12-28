import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';

/// Lays [child], a scroll view, under a [BottomFade.barArea] that follows
/// how much of it is still below the screen: full while there's plenty,
/// none over the content once its end is in view.
class ScrollAwareBottomFade extends StatefulWidget {
  const ScrollAwareBottomFade({required this.child, super.key});

  final Widget child;

  @override
  State<ScrollAwareBottomFade> createState() => _ScrollAwareBottomFadeState();
}

class _ScrollAwareBottomFadeState extends State<ScrollAwareBottomFade> {
  // Only the fade rebuilds as the list scrolls, not the list.
  final _contentBelow = ValueNotifier<double>(0);

  @override
  void dispose() {
    _contentBelow.dispose();
    super.dispose();
  }

  // Offsets come with scroll updates, sizes with metrics notifications
  // (the first layout, a tile expanding, a text size change).
  bool _track(Notification notification) {
    final metrics = switch (notification) {
      ScrollUpdateNotification(:final metrics, depth: 0) => metrics,
      ScrollMetricsNotification(:final metrics, depth: 0) => metrics,
      _ => null,
    };
    if (metrics != null) _contentBelow.value = metrics.extentAfter;
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      NotificationListener(onNotification: _track, child: widget.child),
      ValueListenableBuilder(
        valueListenable: _contentBelow,
        builder: (context, contentBelow, _) =>
            BottomFade.barArea(contentBelow: contentBelow),
      ),
    ],
  );
}
